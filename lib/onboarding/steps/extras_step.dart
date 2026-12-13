import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ranked/l10n/l10n.dart';

import '../../ranking/optin_stages.dart' show OptinRateStage, OptinVotingStage;
import '../../ui/app_colors.dart';

/// Onboarding Seite 2: die zwei Extras, je EINE Bühne + EIN Satz.
///
///   ┌──────────────────────────┐
///   │  Zwei freiwillige Extras │
///   │  [ Bewerten-Bühne ]      │
///   │  RANKING · TÄGLICH       │  du bewertest andere
///   │  [ Showcase-Bühne ]      │
///   │  SHOWCASE · 7 TAGE       │  andere bewerten deine Posts
///   └──────────────────────────┘
///
/// Mehr Text gehört hier nicht hin: Details stehen im Ranking-Opt-in und im
/// VotingExplainerSheet (das ⓘ neben "Showcase").
class ExtrasStep extends StatelessWidget {
  const ExtrasStep({super.key});

  /// So viel Höhe braucht die Seite mindestens, damit die Bühnen nicht
  /// winzig werden. Ist weniger Platz, wird gescrollt.
  static const double _minHeight = 500;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Große Systemschrift -> Texte brauchen mehr Platz -> Mindesthöhe wächst.
    final minHeight = MediaQuery.textScalerOf(context).scale(_minHeight);

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        // Feste Höhe, damit die Bühnen (Flexible) sich den Platz teilen, den
        // die Texte übrig lassen -> passt auf normale Handys ohne Scrollen.
        child: SizedBox(
          height: math.max(constraints.maxHeight, minHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.onboardingExtrasTitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              const _Stage(child: OptinRateStage(onScreen: true)),
              const SizedBox(height: 12),
              _Caption(
                icon: Icons.leaderboard_rounded,
                label: l10n.onboardingWelcomeRankingLabel,
                intro: l10n.onboardingWelcomeRankingIntro,
              ),
              const SizedBox(height: 22),
              const _Stage(child: OptinVotingStage(onScreen: true)),
              const SizedBox(height: 12),
              _Caption(
                icon: Icons.favorite_rounded,
                label: l10n.onboardingWelcomeVotingLabel,
                intro: l10n.onboardingWelcomeVotingIntro,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Eine Bühne, die sich der freien Höhe anpasst (höchstens [_maxHeight]).
///
/// Die Bühnen haben feste Maße. Darum wird die Bühne immer [_designHeight]
/// hoch gebaut und als Ganzes verkleinert/vergrößert. Die Breite rechnen wir
/// vorher gegen, damit sie danach genau die volle Breite füllt.
class _Stage extends StatelessWidget {
  const _Stage({required this.child});

  final Widget child;

  static const double _designHeight = 190;
  static const double _maxHeight = 210;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final height = math.min(constraints.maxHeight, _maxHeight);
          if (height <= 0) return const SizedBox.shrink();
          final width = constraints.maxWidth;
          return SizedBox(
            width: width,
            height: height,
            child: FittedBox(
              child: SizedBox(
                width: width * _designHeight / height,
                height: _designHeight,
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Pille ("RANKING · TÄGLICH") + ein Satz, worum es geht.
class _Caption extends StatelessWidget {
  const _Caption({
    required this.icon,
    required this.label,
    required this.intro,
  });

  final IconData icon;
  final String label;
  final String intro;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  letterSpacing: 0.8,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          intro,
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}
