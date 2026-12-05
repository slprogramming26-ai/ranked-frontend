import 'dart:async' show unawaited;
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'chat_info_sheet.dart';
import 'conversation.dart';
import 'messenger_api_service.dart';
import '../ui/app_colors.dart';
import '../local_data/database.dart';
import '../local_data/tables.dart' show MessageStatus;
import '../ui/net_image.dart';
import '../post/post_api_service.dart';
import '../core/user_api_service.dart';
import 'package:ranked/l10n/l10n.dart';

/// Erkennt einen geteilten Post-Link der Form `ranked://post/<id>`.
///
/// Der Messenger speichert und verschickt den Link als ganz normalen Text –
/// erst beim Rendern der Bubble prüfen wir, ob es ein Post-Link ist, und
/// zeigen dann statt des nackten Textes eine Mini-Vorschau. Liefert die
/// Post-ID zurück oder `null`, wenn der Text kein (sauberer) Post-Link ist.
///
/// Bewusst streng verankert (`^…$`, nur Ziffern): So kann niemand über die
/// Tastatur etwas anderes einschmuggeln (z. B. `ranked://post/5 evil.com`).
int? _tryParsePostId(String text) {
  final match = RegExp(r'^ranked://post/(\d+)$').firstMatch(text.trim());
  if (match == null) return null;
  return int.tryParse(match.group(1)!);
}

/// Erkennt eine Gruppen-Einladung der Form `ranked://group/<code>`.
/// Gleiche Idee (und gleiche strenge Verankerung) wie [_tryParsePostId].
int? _tryParseGroupCode(String text) {
  final match = RegExp(r'^ranked://group/(\d+)$').firstMatch(text.trim());
  if (match == null) return null;
  return int.tryParse(match.group(1)!);
}

class ChatScreen extends StatefulWidget {
  final Conversation conversation;

  // true = der Chat ist eine noch offene Anfrage (Erstkontakt von einem
  // Fremden): statt des Eingabefelds erscheint unten Annehmen/Ablehnen.
  final bool isRequest;

  const ChatScreen({
    super.key,
    required this.conversation,
    this.isRequest = false,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _textController = TextEditingController();
  // Einmal in initState geholt und festgehalten: watch() im build wuerde bei
  // jedem Rebuild eine NEUE Drift-Query starten (alte Subscription weg, volle
  // SQL-Abfrage neu). So bleibt eine Subscription fuer die Lebensdauer des
  // Screens bestehen und feuert nur bei echten DB-Aenderungen.
  late final Stream<List<ChatMessage>> _messages;

  // Lokale Kopie des Request-Zustands: nach "Annehmen" muss nur DIESER
  // Screen umschalten (Composer statt Leiste), kein Neu-Navigieren noetig.
  late bool _isRequest;

  // Name + Bild live aus Drift (Umbenennen, Bild-Upload, Sync) — die
  // Conversation selbst ist nur ein Schnappschuss vom Öffnen. Wie _messages
  // einmal in initState, sonst neue Abfrage bei jedem Rebuild.
  late final Stream<ChatHeader> _header;

  @override
  void initState() {
    super.initState();
    _messages = widget.conversation.watch();
    _header = widget.conversation.watchHeader();
    _isRequest = widget.isRequest;
  }

  @override
  void dispose() {
    _textController.dispose(); // wichtig, sonst Leak
    super.dispose();
  }

  void _send() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    widget.conversation.send(text);
    _textController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final conversation = widget.conversation;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        // Der ganze Header ist tappbar (WhatsApp-Stil) und öffnet das
        // Chat-Info-Sheet (Mini-Profil bzw. Gruppen-Info).
        title: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => showChatInfoSheet(context, conversation),
          child: StreamBuilder<ChatHeader>(
            stream: _header,
            // Schnappschuss als Startwert -> kein leerer erster Frame.
            initialData: (
              title: conversation.title,
              avatarUrl: conversation.avatarUrl,
            ),
            builder: (context, snapshot) {
              final title = snapshot.data!.title;
              final avatarUrl = snapshot.data!.avatarUrl;
              return Row(
                children: [
                  _Avatar(name: title, avatarUrl: avatarUrl),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.onSurface,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Row(
                          children: [
                            Icon(
                              Icons.lock_rounded,
                              size: 10,
                              color: AppColors.onSurfaceVariant.withValues(
                                alpha: 0.8,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              context.l10n.chatEncrypted,
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: _messages,
              builder: (context, snapshot) {
                final messages = snapshot.data ?? [];
                if (messages.isEmpty) return const _EmptyConversation();

                // Datums-Trenner + Nachrichten zu einer flachen Liste mischen
                // (rein aus createdAt abgeleitet, keine Datenänderung).
                final items = _buildItems(messages);

                // reverse: true dreht die Laufrichtung: Index 0 klebt UNTEN,
                // und die Ansicht startet dort — man landet beim Öffnen also
                // automatisch bei der neuesten Nachricht, und neue Nachrichten
                // bleiben "angeheftet". Damit unten auch wirklich das neueste
                // Item liegt, wird der Index gespiegelt (items ist chronologisch).
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                  physics: const BouncingScrollPhysics(),
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final item = items[items.length - 1 - i];
                    if (item is _DateSeparator) {
                      return _DateChip(label: item.label);
                    }
                    final entry = item as _MessageItem;
                    final msg = entry.message;
                    final isMe = msg.senderId == widget.conversation.myUserId;
                    return _MessageBubble(
                      text: msg.message,
                      time: chatTime(context.l10n, msg.createdAt),
                      isMe: isMe,
                      groupedWithPrevious: entry.groupedWithPrevious,
                      status: msg.status,
                      onFailedTap: () => _showFailedSheet(msg),
                    );
                  },
                );
              },
            ),
          ),
          if (_isRequest)
            _RequestBar(onAccept: _acceptRequest, onDecline: _declineRequest)
          else
            _Composer(controller: _textController, onSend: _send),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  //  Nicht gesendete Nachricht: Erneut senden / Loeschen
  // ---------------------------------------------------------------------------

  Future<void> _showFailedSheet(ChatMessage msg) async {
    final action = await showModalBottomSheet<_FailedAction>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const _FailedMessageSheet(),
    );
    if (action == null || !mounted) return;
    // Nicht awaiten: das Ergebnis sieht man an der Bubble selbst (Uhr ->
    // weg bzw. wieder "!"), der Drift-Stream zieht die UI nach.
    switch (action) {
      case _FailedAction.retry:
        unawaited(widget.conversation.retry(msg));
      case _FailedAction.delete:
        unawaited(widget.conversation.deleteFailed(msg));
    }
  }

  // ---------------------------------------------------------------------------
  //  Chat-Anfrage annehmen / ablehnen
  // ---------------------------------------------------------------------------

  // Annehmen = nur das pending-Flag in der Chatliste loeschen. Der Drift-
  // Stream der Chatliste zieht den Chat dann automatisch aus "Anfragen"
  // in die normale Liste.
  Future<void> _acceptRequest() async {
    final dm = widget.conversation as DmConversation;
    await (dm.db.update(dm.db.openChats)
          ..where((t) => t.id.equals(dm.peerId) & t.isGroupChat.equals(false)))
        .write(const OpenChatsCompanion(isPending: Value(false)));
    if (mounted) setState(() => _isRequest = false);
  }

  // Ablehnen loescht die Chatlisten-Zeile (die Nachrichten-Historie bleibt,
  // sie ist reiner Cache). Ohne Blockieren kann dieselbe Person die Anfrage
  // mit ihrer naechsten Nachricht neu erzeugen — deshalb bietet der Dialog
  // das Blockieren gleich mit an.
  Future<void> _declineRequest() async {
    final dm = widget.conversation as DmConversation;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final l10n = context.l10n;

    final action = await showDialog<String>(
      context: context,
      builder: (_) => _DeclineDialog(username: dm.title),
    );
    if (action == null || !mounted) return;

    // Abgelehnt wird auch, wenn das Blockieren scheitert: Die Zeile lokal
    // zu loeschen klappt immer, die Snackbar sagt dann ehrlich Bescheid.
    final blocked = action == 'block'
        ? await UserApiService.blockUser(dm.peerId)
        : null;
    await (dm.db.delete(
      dm.db.openChats,
    )..where((t) => t.id.equals(dm.peerId) & t.isGroupChat.equals(false))).go();
    nav.pop(); // zurueck zur Anfragen-Liste
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: blocked == false
            ? AppColors.primary
            : AppColors.onSurface,
        content: Text(
          switch (blocked) {
            null => l10n.chatDeclined,
            true => l10n.chatDeclinedAndBlocked(dm.title),
            false => l10n.chatDeclinedBlockFailed,
          },
          style: GoogleFonts.inter(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  //  Aufbereitung (reine Darstellung)
  // ---------------------------------------------------------------------------

  List<Object> _buildItems(List<ChatMessage> messages) {
    final items = <Object>[];
    DateTime? lastDay;
    int? lastSender;
    for (final msg in messages) {
      final local = msg.createdAt.toLocal();
      final day = DateTime(local.year, local.month, local.day);
      final newDay = lastDay == null || day != lastDay;
      if (newDay) {
        items.add(_DateSeparator(chatDayLabel(context.l10n, day)));
        lastDay = day;
        lastSender = null;
      }
      items.add(
        _MessageItem(
          message: msg,
          groupedWithPrevious: !newDay && lastSender == msg.senderId,
        ),
      );
      lastSender = msg.senderId;
    }
    return items;
  }
}

// -----------------------------------------------------------------------------
//  Hilfs-Typen für die flache Liste
// -----------------------------------------------------------------------------

class _DateSeparator {
  final String label;
  const _DateSeparator(this.label);
}

class _MessageItem {
  final ChatMessage message;
  final bool groupedWithPrevious;
  const _MessageItem({
    required this.message,
    required this.groupedWithPrevious,
  });
}

// -----------------------------------------------------------------------------
//  Nachrichten-Blase
// -----------------------------------------------------------------------------

class _MessageBubble extends StatelessWidget {
  final String text;
  final String time;
  final bool isMe;
  final bool groupedWithPrevious;
  final MessageStatus status;
  final VoidCallback onFailedTap;

  const _MessageBubble({
    required this.text,
    required this.time,
    required this.isMe,
    required this.groupedWithPrevious,
    required this.status,
    required this.onFailedTap,
  });

  // Eigene failed-Nachricht: Bubble abgeschwaecht + rotes "!" LINKS daneben
  // (auf der roten eigenen Bubble waere ein rotes Icon unsichtbar). Tap auf
  // beides oeffnet Erneut senden / Loeschen. Gilt fuer alle drei Varianten.
  Widget _withFailedMarker(BuildContext context, Widget bubble) {
    if (!isMe || status != MessageStatus.failed) return bubble;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onFailedTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            button: true,
            label: context.l10n.chatMessageFailedTitle,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.priority_high_rounded,
                size: 14,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(child: Opacity(opacity: 0.55, child: bubble)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    // Ist der Text ein geteilter Post-Link? Dann statt der Text-Bubble die
    // Mini-Vorschau rendern (lädt den Post per getPostById nach).
    final postId = _tryParsePostId(text);
    if (postId != null) {
      return Padding(
        padding: EdgeInsets.only(top: groupedWithPrevious ? 2 : 8),
        child: Align(
          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
          child: _withFailedMarker(
            context,
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: width * 0.76),
              child: _PostPreviewCard(
                postId: postId,
                time: time,
                isMe: isMe,
                status: status,
              ),
            ),
          ),
        ),
      );
    }

    // Oder eine Gruppen-Einladung? Dann Card mit Beitreten-Button.
    final groupCode = _tryParseGroupCode(text);
    if (groupCode != null) {
      return Padding(
        padding: EdgeInsets.only(top: groupedWithPrevious ? 2 : 8),
        child: Align(
          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
          child: _withFailedMarker(
            context,
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: width * 0.76),
              child: _GroupInviteCard(
                code: groupCode,
                time: time,
                isMe: isMe,
                status: status,
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(top: groupedWithPrevious ? 2 : 8),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: _withFailedMarker(
          context,
          Container(
            constraints: BoxConstraints(maxWidth: width * 0.76),
            padding: const EdgeInsets.fromLTRB(14, 9, 12, 8),
            decoration: BoxDecoration(
              color: isMe
                  ? AppColors.primary
                  : AppColors.surfaceContainerHigh.withValues(alpha: 0.7),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(isMe ? 20 : 6),
                bottomRight: Radius.circular(isMe ? 6 : 20),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  text,
                  style: GoogleFonts.inter(
                    fontSize: 14.5,
                    height: 1.3,
                    fontWeight: FontWeight.w500,
                    color: isMe ? Colors.white : AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                _TimeLabel(
                  time: time,
                  showPending: isMe && status == MessageStatus.pending,
                  color: isMe
                      ? Colors.white.withValues(alpha: 0.75)
                      : AppColors.onSurfaceVariant.withValues(alpha: 0.8),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Uhrzeit unter einer Bubble. Bei eigenen pending-Nachrichten mit kleiner
/// Uhr daneben ("wird gesendet"). sent bekommt bewusst KEIN Icon: ohne
/// Lesebestaetigung wuerde ein Haken mehr versprechen, als wir wissen.
class _TimeLabel extends StatelessWidget {
  final String time;
  final bool showPending;
  final Color color;

  const _TimeLabel({
    required this.time,
    required this.showPending,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final label = Text(
      time,
      style: GoogleFonts.inter(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: color,
      ),
    );
    if (!showPending) return label;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        label,
        const SizedBox(width: 3),
        Icon(
          Icons.schedule_rounded,
          size: 11,
          color: color,
          semanticLabel: context.l10n.chatMessagePending,
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
//  Mini-Post-Vorschau (geteilter Post im Chat)
// -----------------------------------------------------------------------------

/// Lädt einen geteilten Post einmalig per [PostApiService.getPostById] nach und
/// zeigt eine kompakte Vorschau (Thumbnail, Titel, Autor). Bewusst ein
/// StatefulWidget: so wird das Future in [initState] festgehalten und nicht bei
/// jedem Rebuild (Scrollen, neue Nachricht) neu geladen.
class _PostPreviewCard extends StatefulWidget {
  final int postId;
  final String time;
  final bool isMe;
  final MessageStatus status;

  const _PostPreviewCard({
    required this.postId,
    required this.time,
    required this.isMe,
    required this.status,
  });

  @override
  State<_PostPreviewCard> createState() => _PostPreviewCardState();
}

class _PostPreviewCardState extends State<_PostPreviewCard> {
  late final Future<Map<String, dynamic>?> _postFuture;

  @override
  void initState() {
    super.initState();
    _postFuture = PostApiService.getPostById(widget.postId);
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        // Gleiche Logik wie bei der Text-Bubble: eigene Nachricht = primary,
        // fremde = neutrale Container-Farbe.
        color: widget.isMe
            ? AppColors.primary
            : AppColors.surfaceContainerHigh.withValues(alpha: 0.7),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft: Radius.circular(widget.isMe ? 20 : 6),
          bottomRight: Radius.circular(widget.isMe ? 6 : 20),
        ),
      ),
      child: FutureBuilder<Map<String, dynamic>?>(
        future: _postFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return _wrap(
              SizedBox(
                height: 60,
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      // Auf der roten eigenen Bubble wäre der Standard-Spinner
                      // (primary) unsichtbar.
                      color: widget.isMe ? Colors.white : AppColors.primary,
                    ),
                  ),
                ),
              ),
            );
          }

          final data = snapshot.data;
          // Post gelöscht, kein Zugriff oder Netzfehler → neutrale Card,
          // niemals die rohe URL oder ein Crash.
          if (data == null || data['post'] == null) {
            return _wrap(_buildUnavailable());
          }

          return _wrap(_buildPreview(data['post'] as Map<String, dynamic>));
        },
      ),
    );
  }

  /// Umschlag: Inhalt + Zeitstempel darunter, einheitliches Padding.
  Widget _wrap(Widget child) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: _TimeLabel(
              time: widget.time,
              showPending:
                  widget.isMe && widget.status == MessageStatus.pending,
              color: widget.isMe
                  ? Colors.white.withValues(alpha: 0.75)
                  : AppColors.onSurfaceVariant.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnavailable() {
    final muted = widget.isMe
        ? Colors.white.withValues(alpha: 0.75)
        : AppColors.onSurfaceVariant;
    return Row(
      children: [
        Icon(Icons.hide_source_rounded, size: 20, color: muted),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            context.l10n.chatPostUnavailable,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: muted,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPreview(Map<String, dynamic> post) {
    final title = (post['title'] ?? '').toString();
    final owner = post['owner'] as Map<String, dynamic>?;
    final username =
        owner?['username']?.toString() ?? context.l10n.chatUnknownUser;
    final imageUrl = post['image_url']?.toString();

    // Auf der roten eigenen Bubble wäre primary-auf-primary unsichtbar –
    // dort übernimmt Weiß die Akzent-Rolle.
    final accent = widget.isMe ? Colors.white : AppColors.primary;
    final textColor = widget.isMe ? Colors.white : AppColors.onSurface;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        // TODO: Post-Detail öffnen (nächster Schritt).
      },
      child: SizedBox(
        width: 240,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imageUrl != null && imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image(
                    // Vorschau ist in einer SizedBox mit Breite 240.
                    image: netImage(context, imageUrl, logicalWidth: 240),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                      color: AppColors.surfaceContainerLow,
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(Icons.article_outlined, size: 13, color: accent),
                      const SizedBox(width: 4),
                      Text(
                        '@$username',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                  if (title.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
//  Gruppen-Einladung (geteilter Invite-Code im Chat)
// -----------------------------------------------------------------------------

enum _JoinState { idle, loading, joined }

/// Einladungs-Card für `ranked://group/<code>`-Nachrichten: zeigt den Code und
/// einen Beitreten-Button. Der Button macht genau das, was auch der
/// Code-Dialog in der Chatliste macht (joinGroupByCode + OpenChat anlegen) —
/// nur ohne Tipparbeit. Abgelaufene Codes meldet der Server mit einem Fehler,
/// dann bleibt die Card benutzbar und eine SnackBar erklärt das Problem.
class _GroupInviteCard extends StatefulWidget {
  final int code;
  final String time;
  final bool isMe;
  final MessageStatus status;

  const _GroupInviteCard({
    required this.code,
    required this.time,
    required this.isMe,
    required this.status,
  });

  @override
  State<_GroupInviteCard> createState() => _GroupInviteCardState();
}

class _GroupInviteCardState extends State<_GroupInviteCard> {
  _JoinState _state = _JoinState.idle;

  Future<void> _join() async {
    // Messenger/DB VOR dem ersten await sichern (Screen könnte weg sein).
    final messenger = ScaffoldMessenger.of(context);
    final db = context.read<AppDatabase>();
    final l10n = context.l10n;
    setState(() => _state = _JoinState.loading);

    // Beitritt + Chatlisten-Eintrag (mit Name + Bild) wie beim Code-Dialog.
    final joined = await MessengerApiService.joinGroupAndStore(
      db,
      widget.code,
    );
    if (!mounted) return;

    if (joined == null) {
      setState(() => _state = _JoinState.idle);
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
          content: Text(
            l10n.messengerJoinFailed,
            style: GoogleFonts.inter(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      );
      return;
    }

    setState(() => _state = _JoinState.joined);
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.onSurface,
        content: Text(
          l10n.chatGroupJoinedHint,
          style: GoogleFonts.inter(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Farblogik wie bei der Post-Vorschau: auf der eigenen (roten) Bubble
    // übernimmt Weiß die Akzent-Rolle, sonst primary.
    final accent = widget.isMe ? Colors.white : AppColors.primary;
    final textColor = widget.isMe ? Colors.white : AppColors.onSurface;
    final muted = widget.isMe
        ? Colors.white.withValues(alpha: 0.75)
        : AppColors.onSurfaceVariant;
    // Button invertiert die Bubble-Farben, damit er sich abhebt.
    final buttonBg = widget.isMe ? Colors.white : AppColors.primary;
    final buttonFg = widget.isMe ? AppColors.primary : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: widget.isMe
            ? AppColors.primary
            : AppColors.surfaceContainerHigh.withValues(alpha: 0.7),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft: Radius.circular(widget.isMe ? 20 : 6),
          bottomRight: Radius.circular(widget.isMe ? 6 : 20),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      child: SizedBox(
        width: 220,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.groups_rounded, size: 22, color: accent),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.l10n.chatGroupInvite,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.l10n.chatInviteCode(widget.code),
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: widget.isMe
                  ? null
                  : FilledButton(
                      onPressed: _state == _JoinState.idle ? _join : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: buttonBg,
                        foregroundColor: buttonFg,
                        // "Beigetreten" soll nicht wie ein Fehler aussehen — nur
                        // leicht abgeschwächt.
                        disabledBackgroundColor: buttonBg.withValues(
                          alpha: 0.55,
                        ),
                        disabledForegroundColor: buttonFg.withValues(
                          alpha: 0.9,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _state == _JoinState.loading
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: buttonFg,
                              ),
                            )
                          : Text(
                              _state == _JoinState.joined
                                  ? context.l10n.chatJoined
                                  : context.l10n.messengerJoin,
                              style: GoogleFonts.inter(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: _TimeLabel(
                time: widget.time,
                showPending:
                    widget.isMe && widget.status == MessageStatus.pending,
                color: muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
//  Datums-Chip
// -----------------------------------------------------------------------------

class _DateChip extends StatelessWidget {
  final String label;
  const _DateChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHigh.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
//  Avatar in der AppBar (Initiale aus dem Titel)
// -----------------------------------------------------------------------------

class _Avatar extends StatelessWidget {
  final String name;
  final String? avatarUrl;
  const _Avatar({required this.name, this.avatarUrl});

  @override
  Widget build(BuildContext context) {
    final url = avatarUrl;
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surfaceContainerHighest,
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.1),
          width: 1.5,
        ),
      ),
      child: url != null && url.isNotEmpty
          ? Image(
              image: netImage(context, url, logicalWidth: 38),
              fit: BoxFit.cover,
              width: 38,
              height: 38,
              // Bild kaputt/offline -> zurück zur Initiale statt Fehler-Icon.
              errorBuilder: (_, _, _) => _initial(),
            )
          : _initial(),
    );
  }

  Widget _initial() {
    final letter = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';
    return Text(
      letter,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: AppColors.primary,
      ),
    );
  }
}

// -----------------------------------------------------------------------------
//  Eingabeleiste
// -----------------------------------------------------------------------------

class _Composer extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const _Composer({required this.controller, required this.onSend});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 50),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.06),
                  ),
                ),
                child: Center(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    style: GoogleFonts.inter(
                      fontSize: 14.5,
                      color: AppColors.onSurface,
                    ),
                    decoration: InputDecoration(
                      hintText: context.l10n.chatMessageHint,
                      hintStyle: GoogleFonts.inter(
                        fontSize: 14.5,
                        color: AppColors.onSurfaceVariant,
                      ),
                      border: InputBorder.none,
                      isCollapsed: true,
                    ),
                    onSubmitted: (_) => onSend(),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Der Controller ist selbst ein ValueListenable — so rebuildet bei
            // jedem Tastendruck NUR dieser Button, nicht der ganze Screen.
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) {
                final canSend = value.text.trim().isNotEmpty;
                return GestureDetector(
                  onTap: canSend ? onSend : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: canSend
                          ? AppColors.primary
                          : AppColors.primary.withValues(alpha: 0.35),
                      boxShadow: canSend
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: const Icon(
                      Icons.arrow_upward_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
//  Anfrage-Leiste (ersetzt den Composer, solange der Chat pending ist)
// -----------------------------------------------------------------------------

class _RequestBar extends StatelessWidget {
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _RequestBar({required this.onAccept, required this.onDecline});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.chatAcceptToReply,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onDecline,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      side: BorderSide(
                        color: AppColors.onSurfaceVariant.withValues(
                          alpha: 0.4,
                        ),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      context.l10n.chatDecline,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: onAccept,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      context.l10n.chatAccept,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Nachfrage beim Ablehnen. Gibt per Navigator.pop zurueck:
/// 'decline' = nur ablehnen, 'block' = ablehnen UND blockieren, null = abbrechen.
class _DeclineDialog extends StatelessWidget {
  final String username;
  const _DeclineDialog({required this.username});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_off_rounded,
                color: AppColors.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.chatDeclineDialogTitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.chatDeclineDialogBody(username),
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                height: 1.4,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context, 'decline'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  context.l10n.chatDecline,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context, 'block'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  context.l10n.chatDeclineAndBlock,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                context.l10n.messengerCancel,
                style: GoogleFonts.inter(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
//  Leerer Chat
// -----------------------------------------------------------------------------

class _EmptyConversation extends StatelessWidget {
  const _EmptyConversation();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.waving_hand_rounded,
              color: AppColors.primary,
              size: 32,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            context.l10n.chatEmptyTitle,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.chatEmptyHint,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
//  Sheet fuer nicht gesendete Nachrichten
// -----------------------------------------------------------------------------

enum _FailedAction { retry, delete }

/// Gibt die gewaehlte Aktion per Navigator.pop zurueck; ausgefuehrt wird sie
/// in _ChatScreenState._showFailedSheet (das Sheet kennt die Nachricht nicht).
class _FailedMessageSheet extends StatelessWidget {
  const _FailedMessageSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.onSurfaceVariant.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                l10n.chatMessageFailedTitle,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                l10n.chatMessageFailedBody,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  height: 1.4,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 16),
            _FailedActionTile(
              icon: Icons.refresh_rounded,
              label: l10n.chatMessageRetry,
              subtitle: l10n.chatMessageRetrySubtitle,
              onTap: () => Navigator.pop(context, _FailedAction.retry),
            ),
            const SizedBox(height: 8),
            _FailedActionTile(
              icon: Icons.delete_outline_rounded,
              label: l10n.chatMessageDelete,
              subtitle: l10n.chatMessageDeleteSubtitle,
              onTap: () => Navigator.pop(context, _FailedAction.delete),
            ),
          ],
        ),
      ),
    );
  }
}

// Gleicher Look wie die Aktions-Kacheln im "Neue Unterhaltung"-Sheet
// (messenger.dart, _ActionTile), nur ohne Pfeil.
class _FailedActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _FailedActionTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerHigh.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
