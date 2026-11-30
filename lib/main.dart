import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ranked/messenger/messenger.dart';
import 'package:ranked/post/impression_tracker.dart';
import 'package:ranked/ranking/ranking.dart';
import 'post/posts_feed.dart';
import 'profile/profile.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/api_client.dart';
import 'core/token_storage.dart';
import 'post/create_post.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:provider/provider.dart';
// Nur ProviderScope holen: flutter_riverpod exportiert ebenfalls Namen wie
// Provider und Consumer: ein voller Import wuerde hier mit dem
// provider-Paket kollidieren.
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'post/post_provider.dart';
import 'story/story.dart';
import 'story/story_create_screen.dart';
import 'ui/app_colors.dart';
import 'search/search.dart';
import 'settings/theme_provider.dart';
import 'settings/locale_provider.dart';
import "local_data/database.dart";
import 'messenger/messenger_controller.dart';
import 'package:image_picker/image_picker.dart';
import 'auth/login_screen.dart';
import 'ui/app_nav_bar.dart';
import 'splash_screen.dart';
import 'no_connection_screen.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:ranked/core/route_observer.dart';
import 'package:ranked/l10n/app_localizations.dart';
import 'package:ranked/l10n/l10n.dart';

Future<void> main() async {
  // Haelt den nativen OS-Splash fest, bis Flutter seinen ersten Frame fertig
  // hat (remove() ruft der SplashScreen selbst). Ohne preserve() gaebe es
  // zwischen OS-Splash und erstem Flutter-Frame einen kurzen weissen Blitzer.
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Dark-Mode- und Sprachwahl VOR dem ersten Frame laden (der native Splash
  // steht noch), sonst startet die App hell/deutsch und springt sichtbar um.
  // Record + .wait: beide laufen PARALLEL, und jeder behaelt seinen Typ
  // (Future.wait mit einer Liste gaebe nur List<Object> zurueck).
  final (themeProvider, localeProvider) =
      await (ThemeProvider.load(), LocaleProvider.load()).wait;

  final db = AppDatabase();

  runApp(
    // Diese beiden ueberleben die ganze App-Laufzeit unabhaengig vom Login:
    // ThemeProvider ist eine Geraete-Einstellung, die DB-Instanz wird beim
    // Logout separat per clearDatabase() geleert statt neu erzeugt.
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: localeProvider),
        Provider.value(value: db),
      ],
      child: const SessionScope(child: MyApp()),
    ),
  );
}

// Haelt alles, was an einen eingeloggten User gebunden ist. Bei
// startNewSession() aendert sich der Key -> Flutter disposed den kompletten
// Subtree und baut ihn mit frischen Instanzen neu auf. So bleiben beim
// naechsten Login keine Werte des vorherigen Users im RAM haengen.
//
// Das gilt fuer BEIDE Welten:
// - provider: die ChangeNotifier im MultiProvider unten.
// - Riverpod: der ProviderScope ist der Speicher aller Riverpod-Provider.
//   Er steht deshalb HIER und nicht ganz oben in runApp — sonst wuerde er
//   den Logout ueberleben. Konkret passiert ist das mit den Kommentaren:
//   cacheFor haelt die Liste nach dem Schliessen des Sheets noch eine Weile,
//   und User B bekam dann User A's is_mine (Loeschen statt Melden).
//   Kein zweiter, verschachtelter ProviderScope: ein innerer Scope legt nur
//   ueberschriebene Provider neu an, alle anderen blieben im aeusseren liegen.
class SessionScope extends StatefulWidget {
  const SessionScope({super.key, required this.child});

  final Widget child;

  @override
  State<SessionScope> createState() => SessionScopeState();
}

class SessionScopeState extends State<SessionScope> {
  int _sessionId = 0;

  void startNewSession() => setState(() => _sessionId++);

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      key: ValueKey(_sessionId),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => RankingProvider()),
          ChangeNotifierProvider(create: (_) => PostProvider()),
          ChangeNotifierProvider(create: (_) => StoryProvider()),
          ChangeNotifierProvider(create: (_) => ProfileProvider()),
          ChangeNotifierProvider(create: (_) => MessengerController()),
          ProxyProvider<ProfileProvider, ImpressionTracker>(
            create: (_) => ImpressionTracker(),
            // Laeuft beim Erzeugen und danach bei JEDEM notifyListeners() des
            // ProfileProviders (App-Start-Fetch, Settings-Toggle, forceRefresh).
            // Liefert dasselbe Objekt zurueck — der Tracker wird nie neu gebaut,
            // er bekommt nur den aktuellen Einwilligungs-Stand.
            update: (_, profile, tracker) => tracker!
              ..setEnabled(profile.userdata['impressions_enabled'] == true),
            dispose: (_, tracker) => tracker.dispose(),
          ),
        ],
        child: widget.child,
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    // Haengt an Dark-Mode- und Sprachwahl: setzt vor jedem Build das globale
    // Flag in AppColors und baut bei Umschaltung den kompletten Baum neu auf.
    return Consumer2<ThemeProvider, LocaleProvider>(
      builder: (context, themeProvider, localeProvider, _) {
        AppColors.isDark = themeProvider.isDark;
        return MaterialApp(
          // onGenerateTitle statt title: der Titel kommt aus den ARBs und
          // braucht dafuer einen context UNTER den Localizations.
          onGenerateTitle: (context) => context.l10n.appTitle,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // null = Systemsprache, dann entscheidet der Callback darunter.
          locale: localeProvider.locale,
          localeListResolutionCallback: resolveAppLocale,
          theme: ThemeData(
            useMaterial3: true,
            brightness: themeProvider.isDark
                ? Brightness.dark
                : Brightness.light,
            scaffoldBackgroundColor: AppColors.surface,
            textTheme: GoogleFonts.nunitoTextTheme(),
            fontFamily: GoogleFonts.nunito().fontFamily,
            // This is the theme of your application.
            //
            // TRY THIS: Try running your application with "flutter run". You'll see
            // the application has a purple toolbar. Then, without quitting the app,
            // try changing the seedColor in the colorScheme below to Colors.green
            // and then invoke "hot reload" (save your changes or press the "hot
            // reload" button in a Flutter-supported IDE, or press "r" if you used
            // the command line to start the app).
            //
            // Notice that the counter didn't reset back to zero; the application
            // state is not lost during the reload. To reset the state, use hot
            // restart instead.
            //
            // This works for code too, not just values: Most code changes can be
            // tested with just a hot reload.
            // fromSeed toent alle Neutrals rot (-> Mauve/Lila). Darum die
            // Text-/Linienfarben auf unsere neutralen AppColors ueberschreiben.
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              brightness: themeProvider.isDark
                  ? Brightness.dark
                  : Brightness.light,
            ).copyWith(
              onSurface: AppColors.onSurface,
              onSurfaceVariant: AppColors.onSurfaceVariant,
              outline: AppColors.onSurfaceVariant,
              outlineVariant: AppColors.outlineVariant,
            ),
          ),
          navigatorObservers: [routeObserver],
          home: const MyHomePage(title: 'Flutter Demo Home Page'),
        );
      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({
    super.key,
    required this.title,
    this.initialLoggedIn = false, // Standardmäßig false
  });

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;
  final bool initialLoggedIn;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _currentIndex = 0;
  bool? loggedIn; // null = loading, true = eingeloggt, false = Login-Screen
  // true = Server beim Session-Check nicht erreichbar -> Retry-Screen.
  // Hat Vorrang vor loggedIn (das bleibt solange null).
  bool _offline = false;
  StreamSubscription<void>? _logoutSub;
  late final ThemeProvider _themeProvider;
  // Lazy IndexedStack: Jeder Tab wird erst beim ERSTEN Besuch gebaut
  // (_screens[i] bleibt bis dahin null) und lebt danach im IndexedStack
  // weiter — kein dispose/remount mehr beim Tab-Wechsel, Feed und
  // Scroll-Position bleiben erhalten.
  final List<Widget Function()> _screenBuilders = [
    () => PostsFeed(),
    () => RankingHome(),
    () => MessengerHomescreen(),
    () => Profile(),
    () => SearchPage(),
  ];
  late final List<Widget?> _screens = List<Widget?>.filled(
    _screenBuilders.length,
    null,
  );

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.leanBack);
    _checkExistingSession();
    // Bereits gebaute Tabs lesen AppColors nur beim eigenen Build — ohne
    // diesen Listener bleiben sie nach einem Dark-Mode-Toggle in den alten
    // Farben haengen (siehe Kommentar am Screen-Cache oben).
    _themeProvider = context.read<ThemeProvider>();
    _themeProvider.addListener(_onThemeChanged);
    _logoutSub = ApiClient.forceLogoutStream.listen((_) async {
      if (mounted) {
        final db = context.read<AppDatabase>();
        // ERST den Messenger stoppen, DANN die DB leeren: der Service
        // persistiert eingehende Nachrichten in die DB — andersrum koennte
        // zwischen Leeren und Stoppen noch eine Nachricht reinschreiben.
        await context.read<MessengerController>().shutdown();
        await db.clearDatabase();
        // "Heute gerankt"-Cache haengt am Geraet, nicht am User. VOR
        // startNewSession leeren: der neue RankingProvider liest ihn sofort
        // im Konstruktor.
        await Streak.clear();
        await TargetReveal.clear();
        if (mounted) {
          // Wirft RankingProvider/PostProvider/StoryProvider/ProfileProvider/
          // MessengerController und den kompletten Riverpod-Speicher (z.B.
          // gecachte Kommentare) weg und erzeugt sie neu, damit der naechste
          // User nicht die Werte des vorherigen sieht.
          context
              .findAncestorStateOfType<SessionScopeState>()
              ?.startNewSession();
          setState(() => loggedIn = false);
        }
      }
    });
  }

  Future<void> _checkExistingSession() async {
    // Mindestanzeigedauer des Splashs: laeuft PARALLEL zum Token-Check (der
    // Timer startet jetzt, nicht nach dem Check). Ein Splash, der nach 150ms
    // wieder wegblitzt, wirkt wie ein Glitch — also warten wir am Ende auf
    // beides: Ergebnis da UND Minimum abgelaufen.
    final minSplash = Future<void>.delayed(const Duration(milliseconds: 1100));

    final refreshToken = await TokenStorage.getRefreshToken();
    final result = refreshToken == null
        ? RefreshResult.rejected
        : await ApiClient.tryRefreshOnStart();

    await minSplash;
    if (!mounted) return;
    _applySession(result);
  }

  // Retry-Button im NoConnectionScreen. Ohne Splash-Minimum: der Screen
  // zeigt selbst einen Spinner.
  Future<void> _retrySession() async {
    final result = await ApiClient.tryRefreshOnStart();
    if (!mounted) return;
    _applySession(result);
  }

  // Gemeinsamer Ausgang von Start-Check und Retry: nur rejected fuehrt zum
  // Login, unreachable zum Retry-Screen (Token + DB bleiben unangetastet).
  void _applySession(RefreshResult result) {
    final ok = result == RefreshResult.ok;
    setState(() {
      _offline = result == RefreshResult.unreachable;
      if (!_offline) loggedIn = ok;
    });
    if (ok) {
      _startMessenger();
      _recoverLostPostDraft();
    }
  }

  // Startet den app-weiten Messenger (WebSocket fuer die ganze Session).
  // Wird von BEIDEN Login-Pfaden gerufen: Session-Restore + frischer Login.
  // Doppelt aufrufen ist dank Idempotenz-Guard im Controller ungefaehrlich.
  Future<void> _startMessenger() async {
    final provider = context.read<ProfileProvider>();
    final db = context.read<AppDatabase>();
    final controller = context.read<MessengerController>();
    await provider.fetchUser();
    if (!mounted) return;
    final userId = provider.userdata["id"] as int;
    await controller.init(db, userId);
  }

  Future<void> _recoverLostPostDraft() async {
    final db = context.read<AppDatabase>();

    // Android-only: "Hat der letzte Prozess ein Kamerabild angefordert,
    // das nie ankam?" Wirft nie - alle Ausgaenge kommen als Daten zurueck.
    // Auf iOS ist die Antwort immer isEmpty.
    final lost = defaultTargetPlatform == TargetPlatform.android
        ? await ImagePicker().retrieveLostData()
        : null;
    final lostFile = lost?.file;
    final draft = await db.getPostDraft();

    if (lostFile != null) {
      // Ein verlorenes Foto heisst: der Kill passierte GERADE EBEN mitten im
      // Kamera-Flow -> ohne Nachfrage direkt zurueck in den Screen, der die
      // Kamera angefordert hatte (draftType), als waere nichts gewesen.
      if (draft != null && draft.draftType == 'story') {
        // Marker verbraucht; das Foto reist per Konstruktor mit.
        await db.deletePostDraft();
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                StoryCreateScreen(recoveredImagePath: lostFile.path),
          ),
        );
        return;
      }
      await db.attachImageToPostDraft(lostFile.path);
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CreatePost()),
      );
      return;
    }

    if (draft == null) return;

    // Story-Marker ohne gerettetes Foto: Kill vor dem Abdruecken -> bei
    // Stories gibt es nichts wiederherzustellen, nur aufraeumen.
    if (draft.draftType == 'story') {
      await db.deletePostDraft();
      return;
    }

    // Post-Entwurf ohne Foto: Kill lag vor dem Abdruecken oder laenger
    // zurueck -> hier erst fragen statt ungefragt zu navigieren.
    if (!mounted) return;

    final restore = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.appDraftRestoreTitle),
        content: Text(dialogContext.l10n.appDraftRestoreMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.appDraftDiscardButton),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.appDraftRestoreButton),
          ),
        ],
      ),
    );
    if (!mounted) return;

    if (restore == true) {
      // CreatePost laedt den Entwurf selbst (fetchPostDraft in initState).
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CreatePost()),
      );
    } else {
      await db.deletePostDraft();
    }
  }

  // Wirft alle bereits gebauten Tabs weg, damit sie beim naechsten Anzeigen
  // mit den aktuellen AppColors neu gebaut werden. Kostet Scroll-Position
  // etc. der Tabs, aber ein Dark-Mode-Toggle ist selten genug, dass das ok ist.
  void _onThemeChanged() {
    if (!mounted) return;
    setState(() {
      for (var i = 0; i < _screens.length; i++) {
        _screens[i] = null;
      }
    });
  }

  @override
  void dispose() {
    _themeProvider.removeListener(_onThemeChanged);
    _logoutSub?.cancel();
    super.dispose();
  }

  Future<void> _onLoginSuccess() async {
    final db = context.read<AppDatabase>();
    await db.clearDatabase();
    if (mounted) {
      setState(() {
        // Tab-Cache leeren: sonst wuerden nach einem Re-Login alle vorher
        // besuchten Tabs sofort gleichzeitig starten (und ggf. Daten des
        // alten Users zeigen). So startet der neue User wieder lazy bei Tab 0.
        for (var i = 0; i < _screens.length; i++) {
          _screens[i] = null;
        }
        _currentIndex = 0;
        loggedIn = true;
      });
      _startMessenger();
    }
  }

  @override
  Widget build(BuildContext context) {
    // AnimatedSwitcher blendet zwischen den drei Zustaenden (Splash / Home /
    // Login) weich ueber, statt hart umzuschalten. Er vergleicht Kinder per
    // Key: gleicher Key = kein Uebergang, nur Rebuild — deshalb bekommt jeder
    // Zustand einen festen ValueKey (Tab-Wechsel innerhalb von Home bleiben
    // dadurch uebergangsfrei).
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        // Leichter Zoom dazu: Neues waechst von 97% auf 100%, das alte
        // schrumpft beim Ausblenden (gleiche Animation rueckwaerts).
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.97, end: 1).animate(animation),
          child: child,
        ),
      ),
      child: _buildCurrentState(),
    );
  }

  Widget _buildCurrentState() {
    if (_offline) {
      return NoConnectionScreen(
        key: const ValueKey('offline'),
        onRetry: _retrySession,
      );
    }

    if (loggedIn == null) {
      return const SplashScreen(key: ValueKey('splash'));
    }

    if (loggedIn == true) {
      // Aktuellen Tab bauen, falls er zum ersten Mal besucht wird.
      _screens[_currentIndex] ??= _screenBuilders[_currentIndex]();
      return Scaffold(
        key: const ValueKey('home'),
        backgroundColor: AppColors.surface,
        // IndexedStack haelt alle bereits gebauten Tabs im Baum und zeigt nur
        // den aktiven — die anderen behalten ihren State, werden aber nicht
        // gemalt. Unbesuchte Tabs sind nur leere Platzhalter.
        body: IndexedStack(
          index: _currentIndex,
          children: [
            for (final screen in _screens) screen ?? const SizedBox.shrink(),
          ],
        ),
        bottomNavigationBar: AppNavBar(
          currentIndex: _currentIndex,
          onTabSelected: (i) {
            context.read<ImpressionTracker>().setGate(ImpressionGate.tab ,open: i == 0);
            // Billiger Prefs-Check: so verschwindet/erscheint die Streak-
            // Flamme auch, wenn die App ueber Mitternacht offen war.
            context.read<RankingProvider>().loadRankedToday();
            setState(() => _currentIndex = i);
          },
        ),
      );
    }

    return LoginScreen(
      key: const ValueKey('login'),
      onLoginSuccess: _onLoginSuccess,
    );
  }
}
