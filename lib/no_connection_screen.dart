import 'package:flutter/material.dart';
import 'package:ranked/l10n/l10n.dart';
import 'ui/app_colors.dart';

/// Start-Screen, wenn der Server beim Session-Check nicht erreichbar war
/// (RefreshResult.unreachable). Gleicher Gradient wie der Splash, damit der
/// Wechsel Splash -> hier ruhig wirkt.
///
/// Bewusst KEIN Weg zum Login: ein Re-Login wischt die lokale DB (inkl.
/// ungesendeter Nachrichten). Die Session ist ja nicht ungueltig, nur das
/// Netz fehlt.
class NoConnectionScreen extends StatefulWidget {
  const NoConnectionScreen({super.key, required this.onRetry});

  /// Startet den Session-Check erneut. main.dart entscheidet danach, ob
  /// Home, Login oder wieder dieser Screen kommt.
  final Future<void> Function() onRetry;

  @override
  State<NoConnectionScreen> createState() => _NoConnectionScreenState();
}

class _NoConnectionScreenState extends State<NoConnectionScreen> {
  bool _busy = false;

  Future<void> _retry() async {
    setState(() => _busy = true);
    // Offline scheitert der Request sofort -> ohne Mindestdauer blitzt der
    // Spinner nur auf und es sieht aus, als waere nichts passiert.
    await Future.wait([
      widget.onRetry(),
      Future<void>.delayed(const Duration(milliseconds: 700)),
    ]);
    // Bei Erfolg baut main.dart einen anderen Screen -> wir sind weg.
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryContainer],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                const Spacer(flex: 3),
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                  child: const Icon(
                    Icons.wifi_off_rounded,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  l10n.offlineStartTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.offlineStartMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.45,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const Spacer(flex: 4),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: _busy ? null : _retry,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      disabledBackgroundColor:
                          Colors.white.withValues(alpha: 0.7),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _busy
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.primary,
                            ),
                          )
                        : Text(
                            l10n.offlineStartRetryButton,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
