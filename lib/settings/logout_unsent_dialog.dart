import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../l10n/l10n.dart';
import '../ui/app_colors.dart';

// Logout-Warnung, wenn die Outbox nicht leer ist (pending/failed). Bewusst
// NICHT der generische _confirm-Dialog: der sieht dem normalen Logout zu
// aehnlich, man liest drueber. Hier ist der sichere Weg (Abbrechen) der
// auffaellige, gefuellte Button — "Trotzdem abmelden" nur roter Text.
//
// Gibt true zurueck, wenn trotzdem abgemeldet werden soll; false/null sonst
// (null = Dialog per Tap daneben/Zurueck geschlossen).
Future<bool?> showLogoutUnsentDialog(BuildContext context, int count) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _LogoutUnsentDialog(count: count),
  );
}

class _LogoutUnsentDialog extends StatelessWidget {
  final int count;
  const _LogoutUnsentDialog({required this.count});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final danger = Colors.red.shade700;

    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Warn-Icon im roten Kreis — der erste Blickfang.
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: danger.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  color: danger,
                  size: 34,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.settingsLogoutUnsentTitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 18),

            // Rote Box mit der Zahl: das, was man auf keinen Fall ueberlesen
            // soll. Uhr-Icon = dasselbe Zeichen wie an der pending-Bubble.
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: danger.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: danger.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.schedule_rounded, color: danger, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.settingsLogoutUnsentCount(count),
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: danger,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.settingsLogoutUnsentHint(count),
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.5,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),

            // Sicherer Weg = Haupt-Button.
            SizedBox(
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  l10n.settingsCancelButton,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                l10n.settingsLogoutAnyway,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  color: danger,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
