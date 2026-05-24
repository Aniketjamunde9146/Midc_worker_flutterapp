import 'package:flutter/material.dart';

class AppColors {

  // ── Backgrounds ───────────────────────────────────────────────
  static const Color bgTop           = Color(0xFFF9FBFF);
  static const Color bgBottom        = Color(0xFFEFF6FF);
  static const Color cardWhite       = Color(0xFFFFFFFF);
  static const Color cardSurface     = Color(0xFFF4F7FD);

  // ── Primary Blue (brand) ──────────────────────────────────────
  static const Color primaryBlue         = Color(0xFF3DA5FF);
  static const Color primaryBlueDark     = Color(0xFF1A7FD4);
  static const Color primaryBlueLight    = Color(0xFF82CAFF);
  static const Color primaryBluePale     = Color(0xFFDCEEFF);

  // ── Orange Accent ─────────────────────────────────────────────
  static const Color accentOrange        = Color(0xFFFF8B3D);
  static const Color accentOrangeDark    = Color(0xFFD96220);
  static const Color accentOrangeLight   = Color(0xFFFFB47A);
  static const Color accentOrangePale    = Color(0xFFFFECDE);

  // ── Success Green ─────────────────────────────────────────────
  static const Color successGreen        = Color(0xFF34C97B);
  static const Color successGreenDark    = Color(0xFF1E9A58);
  static const Color successGreenLight   = Color(0xFF7EEAB4);
  static const Color successGreenPale    = Color(0xFFDEF7EC);

  // ── Error Red ─────────────────────────────────────────────────
  static const Color errorRed            = Color(0xFFFF4D6A);
  static const Color errorRedDark        = Color(0xFFCC2244);
  static const Color errorRedLight       = Color(0xFFFF8FA3);
  static const Color errorRedPale        = Color(0xFFFFE0E5);

  // ── Warning Yellow ────────────────────────────────────────────
  static const Color warningYellow       = Color(0xFFFFBF3D);
  static const Color warningYellowDark   = Color(0xFFCC9010);
  static const Color warningYellowLight  = Color(0xFFFFD98A);
  static const Color warningYellowPale   = Color(0xFFFFF4DC);

  // ── Purple (bonus) ────────────────────────────────────────────
  static const Color accentPurple        = Color(0xFF9B6BFF);
  static const Color accentPurpleDark    = Color(0xFF6D3FD4);
  static const Color accentPurpleLight   = Color(0xFFC4A8FF);
  static const Color accentPurplePale    = Color(0xFFEFE8FF);

  // ── Text ──────────────────────────────────────────────────────
  static const Color headingText     = Color(0xFF1E1E2D);
  static const Color bodyText        = Color(0xFF3D3D55);
  static const Color subtitleText    = Color(0xFF9098A7);
  static const Color hintText        = Color(0xFFBCC4D0);
  static const Color disabledText    = Color(0xFFD0D5DD);

  // ── Divider / Border ─────────────────────────────────────────
  static const Color divider         = Color(0xFFEAEEF5);
  static const Color border          = Color(0xFFDDE3EE);

  // ══════════════════════════════════════════════════════════════
  //  LIQUID GRADIENTS
  // ══════════════════════════════════════════════════════════════

  // ── Primary Blue Gradients ────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF3DA5FF), Color(0xFF1A7FD4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primaryGradientSoft = LinearGradient(
    colors: [Color(0xFF82CAFF), Color(0xFF3DA5FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primaryGradientVertical = LinearGradient(
    colors: [Color(0xFF3DA5FF), Color(0xFF1A7FD4)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ── Orange Gradients ──────────────────────────────────────────
  static const LinearGradient orangeGradient = LinearGradient(
    colors: [Color(0xFFFF8B3D), Color(0xFFD96220)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient orangeGradientSoft = LinearGradient(
    colors: [Color(0xFFFFB47A), Color(0xFFFF8B3D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Sunset (Blue → Orange) ────────────────────────────────────
  static const LinearGradient sunsetGradient = LinearGradient(
    colors: [Color(0xFF3DA5FF), Color(0xFFFF8B3D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Ocean (Blue → Purple) ─────────────────────────────────────
  static const LinearGradient oceanGradient = LinearGradient(
    colors: [Color(0xFF3DA5FF), Color(0xFF9B6BFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Mint (Green → Blue) ───────────────────────────────────────
  static const LinearGradient mintGradient = LinearGradient(
    colors: [Color(0xFF34C97B), Color(0xFF3DA5FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Rose (Red → Orange) ───────────────────────────────────────
  static const LinearGradient roseGradient = LinearGradient(
    colors: [Color(0xFFFF4D6A), Color(0xFFFF8B3D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Aurora (Purple → Blue → Green) ───────────────────────────
  static const LinearGradient auroraGradient = LinearGradient(
    colors: [Color(0xFF9B6BFF), Color(0xFF3DA5FF), Color(0xFF34C97B)],
    stops: [0.0, 0.5, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Golden (Yellow → Orange) ──────────────────────────────────
  static const LinearGradient goldenGradient = LinearGradient(
    colors: [Color(0xFFFFBF3D), Color(0xFFFF8B3D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Card Background Gradient ──────────────────────────────────
  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF4F7FD)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ── Page Background Gradient ──────────────────────────────────
  static const LinearGradient bgGradient = LinearGradient(
    colors: [Color(0xFFF9FBFF), Color(0xFFEFF6FF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ══════════════════════════════════════════════════════════════
  //  HELPER — gradient button decoration
  // ══════════════════════════════════════════════════════════════

  static BoxDecoration gradientButton({
    LinearGradient gradient = primaryGradient,
    double radius = 14,
    List<BoxShadow>? shadows,
  }) {
    return BoxDecoration(
      gradient: gradient,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: shadows ??
          [
            BoxShadow(
              color: primaryBlue.withOpacity(0.30),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
    );
  }
}