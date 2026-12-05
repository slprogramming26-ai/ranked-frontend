// =============================================================================
//  Senden: Direktnachrichten und Gruppennachrichten
// =============================================================================
part of 'messenger_api_service.dart';

const _uuid = Uuid();

const _maxWireLength = 4096;

extension MessengerSend on MessengerApiService {
  /// Sendet eine Direktnachricht (Outbox-Prinzip): ERST den Klartext als
  /// pending speichern, offene Anfrage annehmen, DANN _transmitDm
  /// (verschluesseln + ueber den WebSocket schicken). Auf sent setzt erst das
  /// Ack in _persistIncoming. Die client_msg_id ordnet Ack/Error zu und laesst
  /// den Server Retries deduplizieren.
  Future<void> sendDirectMessage(int recipientId, String message) async {
    final clientMsgId = _uuid.v4();

    // Outbox-Prinzip: ERST als pending speichern, DANN senden. Klartext —
    // nicht den Geheimtext.
    await _db.saveDm(
      senderId: _myUserId,
      recipientId: recipientId,
      message: message,
      createdAt: DateTime.now().toUtc(),
      clientMsgId: clientMsgId,
      status: MessageStatus.pending,
    );

    // Selbst senden = deutlichste Zustimmung -> offene Anfrage annehmen.
    // (Gleiche Regel wie in _startPrivateChat, hier zentral fuer ALLE
    // Sendewege: Chat, Share-Sheet. Retry/Flush gehen direkt an _transmitDm —
    // da ist die Anfrage schon beim ersten Versuch angenommen worden.)
    await (_db.update(_db.openChats)..where(
          (t) =>
              t.id.equals(recipientId) &
              t.isGroupChat.equals(false) &
              t.isPending.equals(true),
        ))
        .write(const OpenChatsCompanion(isPending: Value(false)));

    await _transmitDm(
      recipientId: recipientId,
      message: message,
      clientMsgId: clientMsgId,
    );
  }

  Future<void> _transmitDm({
    required int recipientId,
    required String message,
    required String clientMsgId,
  }) async {
    Future<void> markFailed(String why) async {
      debugPrint('[Outbox] DM $clientMsgId failed: $why');
      await _db.markMessageStatus(
        isGroup: false,
        clientMsgId: clientMsgId,
        status: MessageStatus.failed,
      );
    }

    try {
      // Partner-Key holen (Cache → Server)
      final partnerPubKeyB64 = await _getPartnerPublicKey(recipientId);
      if (partnerPubKeyB64 == null) {
        await markFailed('kein Key fuer Partner $recipientId');
        return;
      }

      // Eigenen Secret Key laden. Fehlt er, wird NICHT gesendet — frueher gab
      // es hier einen Klartext-Fallback, der die Nachricht unverschluesselt
      // ueber den Server geschickt haette. Seit Keys nur noch beim Login
      // entstehen (KeySetup), ist "kein eigener Key" ein realer Zustand.
      final mySecretKey = await KeyService.getSecretKey(_myUserId.toString());
      if (mySecretKey == null) {
        await markFailed('eigener Key fehlt');
        return;
      }
      final sodium = await SodiumInit.init();
      final nonce = sodium.randombytes.buf(sodium.crypto.box.nonceBytes);
      final cipher = sodium.crypto.box.easy(
        message: Uint8List.fromList(utf8.encode(message)),
        nonce: nonce,
        publicKey: base64.decode(partnerPubKeyB64),
        secretKey: mySecretKey,
      );
      final combined = Uint8List(nonce.length + cipher.length)
        ..setAll(0, nonce)
        ..setAll(nonce.length, cipher);
      final wireMessage = 'v1:${base64.encode(combined)}';
      if (wireMessage.length > _maxWireLength) {
        await markFailed(
          'zu lang (${wireMessage.length} Zeichen verschluesselt)',
        );
        return;
      }

      _channel?.sink.add(
        jsonEncode({
          'kind': 'dm',
          'to': recipientId,
          'message': wireMessage,
          'client_msg_id': clientMsgId,
        }),
      );
    } catch (e) {
      // Netzfehler (ApiClient wirft offline) -> voruebergehend, bleibt pending.
      debugPrint('[Outbox] DM $clientMsgId bleibt pending: $e');
    }
  }

  /// Sendet eine Gruppennachricht (Outbox-Prinzip): ERST den Klartext als
  /// pending speichern, DANN _transmitGroup — bis zu 4 Anlaeufe durch den
  /// Epochen-/Rekey-Flow: Schluessel besorgen, verschluesseln, senden, auf die
  /// per client_msg_id korrelierte Server-Antwort warten. Ein Ack beendet die
  /// Schleife; den Status sent setzt _persistIncoming.
  Future<void> sendGroupMessage(int groupChatId, String message) async {
    final clientMsgId = _uuid.v4();

    // Klartext sofort als pending in den Verlauf (UI zeigt die Uhr). Das
    // spaetere Sync-Echo (gleiche client_msg_id) wird per insertOrIgnore
    // dedupliziert und hebt den Status auf sent.
    await _db.saveGroupMessage(
      senderId: _myUserId,
      groupChatId: groupChatId,
      message: message,
      createdAt: DateTime.now().toUtc(),
      clientMsgId: clientMsgId,
      status: MessageStatus.pending,
    );

    await _transmitGroup(
      groupChatId: groupChatId,
      message: message,
      clientMsgId: clientMsgId,
    );
  }

  Future<void> _transmitGroup({
    required int groupChatId,
    required String message,
    required String clientMsgId,
  }) async {
    Future<void> markFailed(String why) async {
      debugPrint('[Outbox] GroupMessage $clientMsgId failed: $why');
      await _db.markMessageStatus(
        isGroup: true,
        clientMsgId: clientMsgId,
        status: MessageStatus.failed,
      );
    }

    try {
      // Bis zu ein paar Anlaeufe: senden -> Antwort -> ggf. Schluessel besorgen
      // -> mit gleicher client_msg_id erneut. ack beendet die Schleife.
      for (var attempt = 0; attempt < 4; attempt++) {
        // 1. Epoche bestimmen (lokal -> Server abholen -> notfalls selbst rekeyen)
        var version = await KeyService.getCurrentGroupKeyVersion(groupChatId);
        version ??= await _fetchAndStoreCurrentKey(groupChatId);
        version ??= await _performRekey(groupChatId);
        if (version == null) {
          await markFailed("Kein Schlüssel zu bekommen");
          return;
        } // kein Schluessel zu bekommen -> aufgeben

        // 2. verschluesseln
        final wire = await _encryptGroup(groupChatId, version, message);
        if (wire == null) {
          await markFailed("Verschlüsseln war nicht möglich");
          return;
        }
        if (wire.length > _maxWireLength) {
          await markFailed('zu lang (${wire.length} Zeichen verschluesselt)');
          return;
        }

        // Kein Kanal -> gar nicht erst senden, sonst 10 s Warten ins Leere.
        // Bleibt pending; die Outbox schickt beim naechsten Connect (A4).
        if (_channel == null) return;

        // 3. Antwort-Listener VOR dem Senden scharf schalten (sonst Race),
        //    dann senden.
        final respFuture = _awaitGroupResponse(clientMsgId);
        _channel?.sink.add(
          jsonEncode({
            'kind': 'group',
            'to': groupChatId,
            'message': wire,
            'key_version': version,
            'client_msg_id': clientMsgId,
          }),
        );

        // 4. auf die korrelierte Antwort reagieren
        final resp = await respFuture;
        switch (resp) {
          case MessageAck _:
            return; // zugestellt
          case GroupRekeyRequired _:
            if (await _performRekey(groupChatId) == null) {
              await markFailed("Rekey did not work");
              return;
            }
            continue; // mit neuer Epoche erneut
          case GroupKeyOutdated _:
            await _fetchAndStoreCurrentKey(groupChatId);
            continue; // mit aktueller Epoche erneut
          case ChatErrorEvent _:
            // Status setzt _persistIncoming zentral (false -> failed,
            // retryable -> bleibt pending). Hier nur aufhoeren.
            return;
          default:
            return; // Timeout -> Verbindung wohl weg, bleibt pending
        }
      }
      // Schleife ohne Ack verlassen = Rekey-Pingpong, mehr Anlaeufe helfen nicht.
      await markFailed("Too many retries with no ack");
    } catch (e) {
      // Netzfehler (Key-/Rekey-Abruf wirft offline) -> voruebergehend, bleibt pending.
      debugPrint('[Outbox] GroupMessage $clientMsgId bleibt pending: $e');
    }
  }

  // Wartet auf die ERSTE Server-Antwort zu GENAU diesem Send (gleiche
  // client_msg_id). Antworten/Errors anderer Nachrichten zaehlen nicht —
  // sonst faerbt z.B. ein DM-Error die Gruppennachricht rot. Timeout -> null.
  Future<ChatEvent?> _awaitGroupResponse(
    String clientMsgId, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      return await _events.stream
          .firstWhere(
            (e) =>
                (e is MessageAck && e.clientMsgId == clientMsgId) ||
                (e is GroupRekeyRequired && e.clientMsgId == clientMsgId) ||
                (e is GroupKeyOutdated && e.clientMsgId == clientMsgId) ||
                (e is ChatErrorEvent && e.clientMsgId == clientMsgId),
          )
          .timeout(timeout);
    } catch (_) {
      return null;
    }
  }

  /// "Erneut senden" aus der UI, nur fuer eigene failed-Nachrichten. Gleiche
  /// client_msg_id: war die Nachricht doch schon auf dem Server (Ack verloren),
  /// erkennt er das Duplikat und antwortet mit ack -> sent, kein Doppel beim
  /// Partner.
  Future<void> retryMessage({
    required bool isGroup,
    required String clientMsgId,
  }) async {
    // Erst laden + pruefen: zwischen Anzeige und Tap kann der Sync die
    // Nachricht schon auf sent gehoben haben -> dann nichts tun.
    final dm = isGroup ? null : await _db.getOwnDm(clientMsgId);
    final group = isGroup ? await _db.getOwnGroupMessage(clientMsgId) : null;
    if ((dm?.status ?? group?.status) != MessageStatus.failed) return;

    // Dann pending: die Uhr erscheint sofort. Scheitert der Versuch am Netz,
    // bleibt sie pending und _flushOutbox nimmt sie beim naechsten Connect mit.
    // Ein endgueltiger Fehler setzt _transmit* wieder auf failed.
    await _db.markMessageStatus(
      isGroup: isGroup,
      clientMsgId: clientMsgId,
      status: MessageStatus.pending,
    );

    if (dm != null) {
      await _transmitDm(
        recipientId: dm.recipientId,
        message: dm.message,
        clientMsgId: clientMsgId,
      );
    } else if (group != null) {
      await _transmitGroup(
        groupChatId: group.groupChatId,
        message: group.message,
        clientMsgId: clientMsgId,
      );
    }
  }

  /// Outbox leeren: schickt alle eigenen pending-Nachrichten erneut, mit
  /// ihrer ALTEN client_msg_id (Server dedupliziert). Gehoert zu GENAU einer
  /// Verbindung: wird sie geschlossen oder ersetzt, hoert der Lauf auf.
  Future<void> _flushOutbox(WebSocketChannel channel) async {
    try {
      await channel.ready;
      final dms = await _db.getPendingDms(_myUserId);
      final groupMessages = await _db.getPendingGroupMessages(_myUserId);
      if (dms.isEmpty && groupMessages.isEmpty) return;
      debugPrint(
        '[Outbox] flush: ${dms.length} DMs, ${groupMessages.length} Gruppen Nachrichten',
      );

      for (final m in dms) {
        if (!identical(_channel, channel)) return;
        await _transmitDm(
          recipientId: m.recipientId,
          message: m.message,
          clientMsgId: m.clientMsgId!,
        );
      }
      for (final m in groupMessages) {
        if (!identical(_channel, channel)) return;
        await _transmitGroup(
          groupChatId: m.groupChatId,
          message: m.message,
          clientMsgId: m.clientMsgId!,
        );
      }
    } catch (e) {
      debugPrint('[Outbox] flush abgebrochen: $e');
    }
  }
}
