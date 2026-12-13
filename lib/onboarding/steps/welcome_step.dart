import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ranked/l10n/l10n.dart';

import '../../ranking/optin_stages.dart' show OptinFeedStage;
import '../../ui/app_colors.dart';

/// Onboarding Seite 1: Pulse ist eine Social-Media-App.
///
///   ┌──────────────────────────┐
///   │  Willkommen im Pulse     │
///   │  Posts, Stories, Chats   │
///   │  [ Feed-Bühne ]          │
///   │  (✓) Extras freiwillig   │
///   └──────────────────────────┘
///
/// Bewusst kurz (Tester-Feedback 13.12.: die alte Scroll-Seite war zu
/// anstrengend). Ranking + Showcase kommen auf Seite 2 (extras_step.dart).
class WelcomeStep extends StatelessWidget {
  const WelcomeStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(
      // Mittig, wenn alles passt - scrollbar, wenn nicht (kleines Display,
      // große Schrift).
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              Text(
                l10n.onboardingWelcomeTitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  height: 1,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.onboardingWelcomeSubtitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              // Läuft immer: der PageView baut nur die Seite, die man gerade sieht.
              const SizedBox(
                height: 200,
                child: OptinFeedStage(onScreen: true),
              ),
              const SizedBox(height: 18),
              _OptionalHint(text: l10n.onboardingWelcomeOptional),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Ranking und Showcase sind freiwillig ..." als dezente Pille.
class _OptionalHint extends StatelessWidget {
  const _OptionalHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.onSurface,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
