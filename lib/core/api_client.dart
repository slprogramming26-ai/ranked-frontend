import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'api_config.dart';
import '../moderation/suspension.dart';
import 'token_storage.dart';

/// Ergebnis eines Refresh-Versuchs. Nur [rejected] heisst "Token ungueltig"
/// -> Logout. [unreachable] = Server nicht erreichbar / ueberlastet: wir
/// wissen nichts ueber das Token -> NICHT ausloggen, sonst wischt ein
/// Funkloch die lokale DB (inkl. Outbox).
enum RefreshResult { ok, rejected, unreachable }

class ApiClient {
  static const String baseUrl = ApiConfig.baseUrl;

  // EIN wiederverwendeter Client fuer alle Requests. Die Top-Level-Funktionen
  // http.get/post/... erzeugen intern pro Aufruf einen frischen Client ->
  // jedes Mal neuer TCP+TLS-Handshake. Dieser hier haelt die Verbindung offen
  // (Keep-Alive), Folge-Requests sparen sich den Verbindungsaufbau.
  static final http.Client _client = http.Client();

  // Refresh mit Single-Flight-Lock


  static Future<RefreshResult>? _refreshing;

  static Future<RefreshResult> _refreshOnce() {
    // ??= startet _runRefresh nur, wenn gerade keins läuft. Alle parallelen
    // 401-Handler bekommen dadurch DASSELBE Future und warten gemeinsam darauf.
    _refreshing ??= _runRefresh();
    return _refreshing!;
  }

  static Future<RefreshResult> _runRefresh() async {
    try {
      return await _refresh();
    } finally {
      _refreshing = null; // Lock freigeben, egal ob Erfolg oder Fehler
    }
  }

  static Future<RefreshResult> _refresh() async {
    final refreshToken = await TokenStorage.getRefreshToken();
    if (refreshToken == null) return RefreshResult.rejected; // gar kein Token -> direkt raus

    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/refresh'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'refresh_token': refreshToken}),
          )
          // Ohne Limit haengt der Splash bei Schneckennetz beliebig lange.
          .timeout(const Duration(seconds: 10));
      final status = response.statusCode;
      if (status == 200) {
        final data = jsonDecode(response.body);
        // Rotation: neues Paar speichern (alter refresh_token ist serverseitig weg)
        await TokenStorage.saveRefreshToken(data['refresh_token']);
        await TokenStorage.saveToken(data['access_token']);
        return RefreshResult.ok;
      }
      // 4xx = der Server hat das Token angeschaut und Nein gesagt.
      // Ausnahmen 408 (Timeout) + 429 (Rate-Limit): voruebergehend, kein
      // Urteil ueber das Token.
      if (status >= 400 && status < 500 && status != 408 && status != 429) {
        return RefreshResult.rejected;
      }
      return RefreshResult.unreachable; // 5xx & Co.
    } catch (e) {
      // Kein Netz (SocketException), Timeout, kaputte Antwort: kein Urteil
      // ueber das Token -> nicht ausloggen.
      return RefreshResult.unreachable;
    }
  }

  // ---------------------------------------------------------------------------
  // Kern: Request senden, bei 401 einmal refreshen + wiederholen
  // ---------------------------------------------------------------------------

  /// Führt [sender] aus (bekommt den aktuellen access_token). Ist die Antwort
  /// 401: refreshen und den Request GENAU EINMAL wiederholen.
  static Future<http.Response> _send(
    Future<http.Response> Function(String token) sender,
  ) async {
    final token = await TokenStorage.getToken() ?? '';
    var response = await sender(token);

    if (response.statusCode == 401) {
      final result = await _refreshOnce();
      if (result != RefreshResult.ok) {
        // Nur ein echtes Nein loggt aus. Bei unreachable bleibt die Session
        // (und die DB) erhalten; der Aufrufer sieht das 401 wie einen Fehler.
        if (result == RefreshResult.rejected) await _forceLogout();
        return response; // unverändertes 401 zurück -> Aufrufer reagiert
      }
      final newToken = await TokenStorage.getToken() ?? '';
      response = await sender(newToken); // genau ein Retry mit frischem Token
    }

    // Erst NACH dem 401-Block pruefen: bei abgelaufenem Token kommt das 403
    // erst beim Retry mit dem frischen Token.
    final suspension = Suspension.fromResponse(response);
    if (suspension != null) await _forceLogout(suspension: suspension);
    return response;
  }

  /// Beim App-Start aufrufen: Refresh-Token vorhanden → /refresh → Ergebnis.
  static Future<RefreshResult> tryRefreshOnStart() => _refreshOnce();

  // Widget hört auf diesen Stream und reagiert mit DB-Wipe + Navigation.
  static final _forceLogoutController = StreamController<void>.broadcast();
  static Stream<void> get forceLogoutStream => _forceLogoutController.stream;

  // Briefkasten fuer den Login-Screen: die Sperre, wegen der zuletzt
  // ausgeloggt wurde. Static, weil startNewSession() main.dart und den
  // LoginScreen neu baut -> ein Feld dort waere sofort wieder weg.
  static Suspension? _pendingSuspension;

  /// Liest und loescht in einem Schritt (wie KeySetup.takeLogoutNotice),
  /// damit der Gesperrt-Screen nur einmal erscheint.
  static Suspension? takeSuspension() {
    final suspension = _pendingSuspension;
    _pendingSuspension = null;
    return suspension;
  }

  // Verhindert, dass parallele 401s den Logout N-mal auslösen.
  static bool _loggingOut = false;

  static Future<void> _forceLogout({Suspension? suspension}) async {
    if (_loggingOut) return; // schon am Ausloggen -> zweiter Aufrufer raus
    _loggingOut = true;
    // VOR dem Stream-Event einwerfen: der Listener baut den LoginScreen neu,
    // und der schaut in initState in den Briefkasten.
    _pendingSuspension = suspension;
    await TokenStorage.clearAll();
    _forceLogoutController.add(null);
  }

  /// Nach erfolgreichem Login aufrufen: gibt den Logout-Riegel wieder frei,
  /// damit ein spaeterer Zwangs-Logout in derselben App-Session greift.
  static void resetLogoutGuard() => _loggingOut = false;

  /// Freiwilliger Logout (Logout-Button / nach Account-Loeschung):
  /// Token loeschen und denselben Stream feuern wie der Zwangs-Logout.
  /// main.dart reagiert darauf mit lokalem DB-Wipe + Ruecksprung zum Login.
  static Future<void> logout() async {
    await TokenStorage.clearAll();
    _forceLogoutController.add(null);
  }

  // Öffentliche Methoden – spiegeln http.* wider, hängen Auth automatisch an.
  // Jede baut eine Closure (token) => echter Request und gibt sie an _send.


  static Future<http.Response> get(Uri url, {Map<String, String>? headers}) {
    return _send((token) => _client.get(url, headers: _auth(token, headers)));
  }

  static Future<http.Response> post(Uri url,
      {Object? body, Map<String, String>? headers}) {
    return _send((token) =>
        _client.post(url, headers: _auth(token, headers), body: body));
  }

  static Future<http.Response> put(Uri url,
      {Object? body, Map<String, String>? headers}) {
    return _send((token) =>
        _client.put(url, headers: _auth(token, headers), body: body));
  }

  static Future<http.Response> patch(Uri url,
      {Object? body, Map<String, String>? headers}) {
    return _send((token) =>
        _client.patch(url, headers: _auth(token, headers), body: body));
  }

  static Future<http.Response> delete(Uri url, {Object? body, Map<String, String>? headers}) {
    return _send(
        (token) => _client.delete(url, headers: _auth(token, headers), body:  body));
  }

  /// Nach WS-Close 4003: einen REST-Request machen, damit _send die
  /// Sperre (banned_until, ban_reason) mitbekommt und den Logout auslöst.
  static Future<void> checkSuspension() async {
    try {
      await get(Uri.parse('$baseUrl/users/'));
    } catch (_) {}
  }

  static Future<http.Response> uploadFile(Uri url, File file,
      {String field = 'file'}) {
    return _send((token) async {
      final request = http.MultipartRequest('POST', url);
      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(await http.MultipartFile.fromPath(
        field,
        file.path,
        contentType: MediaType('image', 'jpeg'),
      ));
      // request.send() wuerde intern wieder einen Einweg-Client bauen —
      // deshalb explizit ueber unseren wiederverwendeten Client schicken.
      final streamed = await _client.send(request);
      return http.Response.fromStream(streamed);
    });
  }

  static Map<String, String> _auth(String token, Map<String, String>? extra) {
    return {
      'Authorization': 'Bearer $token',
      ...?extra,
    };
  }
}