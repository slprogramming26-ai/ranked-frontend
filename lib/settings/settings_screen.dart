import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../ui/app_colors.dart';
import '../core/api_client.dart';
import '../e2ee/key_service.dart';
import 'language_sheet.dart';
import 'locale_provider.dart';
import '../ui/location_picker.dart';
import '../moderation/blocked_accounts_screen.dart';
import '../moderation/moderation_home.dart';
import '../moderation/my_moderation_screen.dart';
import '../profile/profile.dart';
import 'theme_provider.dart';
import '../core/user_api_service.dart';
import '../l10n/l10n.dart';
import '../post/post_provider.dart';
import '../local_data/database.dart';
import 'logout_unsent_dialog.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _busy = false; // blockt Doppel-Taps waehrend Logout/Delete laufen

  // Aktueller Heimatort ({id, name} oder null), kommt aus GET /users/.
  Map<String, dynamic>? _location;
  bool _locationLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    // fetchUser() ist geguarded (_hasFetched) — meist schon seit dem Login
    // geladen, kein zusaetzlicher Request noetig.
    final provider = context.read<ProfileProvider>();
    await provider.fetchUser();
    if (!mounted) return;
    setState(() {
      _location = provider.userdata['location'] as Map<String, dynamic>?;
      _locationLoading = false;
    });
  }

  // ── Standort ──────────────────────────────────────────────────────────────
  Future<void> _handlePickLocation() async {
    final loc = await showLocationPicker(context);
    if (loc == null || !mounted) return;

    setState(() => _busy = true);
    final ok = await UserApiService.setLocation(loc['id'] as int);
    if (!mounted) return;
    setState(() {
      // Erst nach Server-OK anzeigen — sonst zeigt die Zeile einen Ort,
      // den das Backend nie gespeichert hat.
      if (ok) _location = loc;
      _busy = false;
    });
    if (!ok) _showSnack(context.l10n.settingsLocationFailed);
  }

  Future<void> _handleClearLocation() async {
    final confirmed = await _confirm(
      title: context.l10n.settingsClearLocationTitle,
      message: context.l10n.settingsClearLocationMessage,
      confirmLabel: context.l10n.settingsClearLocationButton,
      destructive: false,
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    final ok = await UserApiService.setLocation(null);
    if (!mounted) return;
    setState(() {
      if (ok) _location = null;
      _busy = false;
    });
    if (!ok) _showSnack(context.l10n.settingsClearLocationError);
  }

  // ── Daten & Personalisierung ──────────────────────────────────────────────
  // Beide Werte leben im ProfileProvider (userdata). Erst nach Server-OK
  // lokal setzen — die Ausnahme ist das Ausschalten der Nutzungsdaten, siehe
  // unten.

  Future<void> _handlePersonalizedToggle(bool value) async {
    final profile = context.read<ProfileProvider>();
    final postProvider = context.read<PostProvider>();
    setState(() => _busy = true);
    final ok = await UserApiService.setPrivacyFlag('personalized_feed', value);
    // Provider lebt laenger als dieser Screen -> auch ohne mounted updaten.
    if (ok) {
      profile.setUserField('personalized_feed', value);
      postProvider.requestReload();
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) _showSnack(context.l10n.settingsPrivacyToggleFailed);
  }

  Future<void> _handleImpressionsToggle(bool value) async {
    final profile = context.read<ProfileProvider>();

    // Einschalten: bewusst ohne Dialog und ohne Hervorhebung — eine Einwilligung
    // darf nicht leichter zu geben als zurueckzuziehen sein (kein Dark Pattern).
    // Ausschalten: Dialog, weil serverseitig Daten geloescht werden.
    if (!value) {
      final confirmed = await _confirm(
        title: context.l10n.settingsImpressionsOffTitle,
        message: context.l10n.settingsImpressionsOffMessage,
        confirmLabel: context.l10n.settingsImpressionsOffButton,
        destructive: true,
      );
      if (confirmed != true || !mounted) return;
      // ERST lokal aus, DANN PUT: Der ProxyProvider in main.dart ruft sofort
      // tracker.setEnabled(false) -> Records verworfen, kein Flush mehr.
      // Andersrum koennte der 10-s-Timer zwischen PUT und Antwort noch
      // Daten nachschicken, nachdem der Server schon geloescht hat.
      profile.setUserField('impressions_enabled', false);
    }

    setState(() => _busy = true);
    final ok =
        await UserApiService.setPrivacyFlag('impressions_enabled', value);
    // Server-Stand ist die Wahrheit: bei Erfolg der neue Wert, sonst der alte.
    // Deckt alle 4 Faelle ab — u. a. "Ausschalten fehlgeschlagen" -> wieder
    // true, damit der Schalter nicht "aus" zeigt, waehrend der Server noch
    // speichert.
    profile.setUserField('impressions_enabled', ok ? value : !value);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) _showSnack(context.l10n.settingsPrivacyToggleFailed);
  }

  // ── Logout ────────────────────────────────────────────────────────────────
  Future<void> _handleLogout() async {
    final db = context.read<AppDatabase>();
    final unsentMessages = await db.countUnsentMessages();
    if (!mounted) return;

    // Outbox nicht leer -> eigener Warn-Dialog: der DB-Wipe beim Logout
    // loescht pending/failed Nachrichten, die der Partner nie bekommen hat.
    final confirmed = unsentMessages > 0
        ? await showLogoutUnsentDialog(context, unsentMessages)
        : await _confirm(
            title: context.l10n.settingsLogoutTitle,
            message: context.l10n.settingsLogoutMessage,
            confirmLabel: context.l10n.settingsLogout,
            destructive: false,
          );
    if (confirmed != true) return;

    setState(() => _busy = true);
    // logout() loescht die Token und feuert den forceLogoutStream.
    // main.dart wiped daraufhin die lokale DB und springt zum Login.
    // TODO: sobald der /logout-Endpoint steht, vorher serverseitig invalidieren.
    await ApiClient.logout();
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  // ── Account loeschen ────────────────────────────────────────────────────────
  Future<void> _handleDelete() async {
    // Vor dem ersten await lesen, damit kein BuildContext ueber die
    // Dialog-/Request-Luecken hinweg gebraucht wird.
    final userId = context.read<ProfileProvider>().userdata['id'] as int?;
    final confirmed = await _confirm(
      title: context.l10n.settingsDeleteAccountTitle,
      message: context.l10n.settingsDeleteAccountMessage,
      confirmLabel: context.l10n.settingsDeleteAccountButton,
      destructive: true,
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    final ok = await UserApiService.deleteUser();
    if (!mounted) return;

    if (ok) {
      // Server hat den Account geloescht -> E2EE-Keypair ebenfalls loeschen
      // (anders als Logout, wo der Key fuer spaeteres Wieder-Einloggen bleibt).
      if (userId != null) await KeyService.deleteKeypair(userId.toString());
      // Lokal genauso aufraeumen wie beim Logout: Token weg, DB-Wipe +
      // Ruecksprung zum Login via Stream.
      await ApiClient.logout();
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } else {
      setState(() => _busy = false);
      _showSnack(context.l10n.settingsDeleteFailed);
    }
  }

  // ── Generischer Bestaetigungs-Dialog ────────────────────────────────────────
  Future<bool?> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
    required bool destructive,
  }) {
    final accent = destructive ? Colors.red.shade700 : AppColors.primary;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            color: AppColors.onSurface,
          ),
        ),
        content: Text(
          message,
          style: GoogleFonts.inter(
            fontSize: 14,
            height: 1.5,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              context.l10n.settingsCancelButton,
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              confirmLabel,
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), backgroundColor: AppColors.onSurface),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final language = context.watch<LocaleProvider>();
    // watch: Laedt das Profil noch, ist die Rolle erst "user" und die
    // Moderations-Kachel taucht auf, sobald die Daten da sind.
    final profile = context.watch<ProfileProvider>();
    final role = profile.role;
    // personalized_feed ist Opt-out (fehlt/null = an), impressions_enabled
    // Opt-in (fehlt/null = aus) — daher != false vs. == true.
    final personalized = profile.userdata['personalized_feed'] != false;
    final impressions = profile.userdata['impressions_enabled'] == true;
    // Solange das Profil laedt, zeigen die Schalter nur Defaults -> sperren.
    final privacyLocked = _busy || _locationLoading;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
              children: [
                // ── Header ───────────────────────────────────────────────
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      behavior: HitTestBehavior.opaque,
                      child: Icon(Icons.arrow_back,
                          color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      context.l10n.settingsTitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.onSurface,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // ── Moderation (nur Mods/Admins) ─────────────────────────
                // Nur Optik: Die echte Rechte-Pruefung macht das Backend.
                if (role.canModerate) ...[
                  _SectionLabel(context.l10n.settingsSectionModeration),
                  _SettingsCard(
                    children: [
                      _SettingsTile(
                        icon: Icons.admin_panel_settings_outlined,
                        title: context.l10n.settingsModeration,
                        subtitle: context.l10n.settingsModerationSubtitle,
                        trailing: Icon(Icons.chevron_right,
                            color: AppColors.onSurfaceVariant, size: 22),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ModerationHome(role: role),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],

                // ── Darstellung ──────────────────────────────────────────
                _SectionLabel(context.l10n.settingsSectionAppearance),
                _SettingsCard(
                  children: [
                    _SettingsTile(
                      icon: Icons.dark_mode_outlined,
                      title: context.l10n.settingsDarkMode,
                      subtitle: context.l10n.settingsDarkModeSubtitle,
                      trailing: Switch(
                        value: theme.isDark,
                        activeColor: AppColors.primary,
                        onChanged: (v) => theme.toggle(v),
                      ),
                    ),
                    const _TileDivider(),
                    _SettingsTile(
                      icon: Icons.translate_rounded,
                      title: context.l10n.settingsLanguage,
                      subtitle:
                          appLanguageLabel(language.language, context.l10n),
                      trailing: Icon(Icons.chevron_right,
                          color: AppColors.onSurfaceVariant, size: 22),
                      onTap: () async {
                        final picked = await showLanguageSheet(
                          context,
                          current: language.language,
                        );
                        // null = weggewischt. Kein mounted-Check noetig:
                        // language ist der Provider, nicht dieser Screen.
                        if (picked != null) language.setLanguage(picked);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Profil ───────────────────────────────────────────────
                _SectionLabel(context.l10n.settingsSectionProfile),
                _SettingsCard(
                  children: [
                    _SettingsTile(
                      icon: Icons.location_on_outlined,
                      title: context.l10n.settingsLocation,
                      subtitle: _locationLoading
                          ? context.l10n.settingsLocationLoading
                          : (_location?['name'] as String? ??
                              context.l10n.settingsLocationNotSet),
                      trailing: _location == null
                          ? Icon(Icons.chevron_right,
                              color: AppColors.onSurfaceVariant, size: 22)
                          : IconButton(
                              icon: Icon(Icons.close,
                                  color: AppColors.onSurfaceVariant, size: 20),
                              tooltip: context.l10n.settingsRemoveLocation,
                              onPressed: _busy ? null : _handleClearLocation,
                            ),
                      onTap:
                          _busy || _locationLoading ? null : _handlePickLocation,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Privatsphaere ────────────────────────────────────────
                _SectionLabel(context.l10n.settingsSectionPrivacy),
                _SettingsCard(
                  children: [
                    _SettingsTile(
                      icon: Icons.block_rounded,
                      title: context.l10n.settingsBlockedAccounts,
                      subtitle: context.l10n.settingsBlockedAccountsSubtitle,
                      trailing: Icon(Icons.chevron_right,
                          color: AppColors.onSurfaceVariant, size: 22),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const BlockedAccountsScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Daten & Personalisierung ─────────────────────────────
                _SectionLabel(context.l10n.settingsSectionData),
                _SettingsCard(
                  children: [
                    _SettingsTile(
                      icon: Icons.auto_awesome_outlined,
                      title: context.l10n.settingsPersonalized,
                      subtitle: context.l10n.settingsPersonalizedSubtitle,
                      trailing: Switch(
                        value: personalized,
                        activeColor: AppColors.primary,
                        onChanged:
                            privacyLocked ? null : _handlePersonalizedToggle,
                      ),
                    ),
                    const _TileDivider(),
                    _SettingsTile(
                      icon: Icons.insights_outlined,
                      title: context.l10n.settingsImpressions,
                      subtitle: context.l10n.settingsImpressionsSubtitle,
                      trailing: Switch(
                        value: impressions,
                        activeColor: AppColors.primary,
                        onChanged:
                            privacyLocked ? null : _handleImpressionsToggle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Rechtliches ──────────────────────────────────────────
                _SectionLabel(context.l10n.settingsSectionLegal),
                _SettingsCard(
                  children: [
                    _SettingsTile(
                      icon: Icons.shield_outlined,
                      title: context.l10n.settingsPrivacy,
                      subtitle: context.l10n.settingsPrivacySubtitle,
                      trailing: Icon(Icons.chevron_right,
                          color: AppColors.onSurfaceVariant, size: 22),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const _DsgvoScreen()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Account ──────────────────────────────────────────────
                _SectionLabel(context.l10n.settingsSectionAccount),
                _SettingsCard(
                  children: [
                    _SettingsTile(
                      icon: Icons.verified_user_outlined,
                      title: context.l10n.accountStatusTitle,
                      subtitle: context.l10n.settingsAccountStatusSubtitle,
                      trailing: Icon(Icons.chevron_right,
                          color: AppColors.onSurfaceVariant, size: 22),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const MyModerationScreen(),
                        ),
                      ),
                    ),
                    const _TileDivider(),
                    _SettingsTile(
                      icon: Icons.logout,
                      title: context.l10n.settingsLogout,
                      onTap: _busy ? null : _handleLogout,
                    ),
                    const _TileDivider(),
                    _SettingsTile(
                      icon: Icons.delete_outline,
                      title: context.l10n.settingsDeleteAccount,
                      destructive: true,
                      onTap: _busy ? null : _handleDelete,
                    ),
                  ],
                ),
              ],
            ),

            // Lade-Overlay waehrend Logout/Delete
            if (_busy)
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.15),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Abschnitts-Ueberschrift ───────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 10),
        child: Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: AppColors.onSurfaceVariant,
          ),
        ),
      );
}

// ── Karte, die Tiles gruppiert ────────────────────────────────────────────────
class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.07)),
        ),
        child: Column(children: children),
      );
}

class _TileDivider extends StatelessWidget {
  const _TileDivider();

  @override
  Widget build(BuildContext context) => Divider(
        height: 1,
        thickness: 1,
        indent: 60,
        color: AppColors.primary.withValues(alpha: 0.06),
      );
}

// ── Einzelne Zeile ────────────────────────────────────────────────────────────
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color fg = destructive ? Colors.red.shade700 : AppColors.onSurface;
    final Color iconColor =
        destructive ? Colors.red.shade700 : AppColors.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

// ── DSGVO / Datenschutz-Info ──────────────────────────────────────────────────
class _DsgvoScreen extends StatelessWidget {
  const _DsgvoScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  behavior: HitTestBehavior.opaque,
                  child: Icon(Icons.arrow_back,
                      color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 16),
                Text(
                  context.l10n.settingsDsgvoTitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurface,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              'Platzhalter – hier kommt der finale Datenschutz-Text rein.',
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.7,
                color: AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}