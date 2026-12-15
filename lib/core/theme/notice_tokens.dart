import 'package:material_ui/material_ui.dart';

double _lerpValue(double a, double b, double t) => a + (b - a) * t;

class NoticeTokens extends ThemeExtension<NoticeTokens> {
  const NoticeTokens({
    required this.primary,
    required this.onPrimary,
    required this.background,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.border,
    required this.skeleton,
    required this.tile,
    required this.tint,
    required this.errorTint,
    required this.error,
    required this.snackbarBg,
    required this.snackbarText,
    required this.snackbarAction,
    required this.readOpacity,
    required this.chipPadding,
    required this.spaceXs,
    required this.spaceSm,
    required this.spaceMd,
    required this.spaceLg,
    required this.spaceXl,
    required this.tileSize,
    required this.skeletonTileSize,
    required this.chipHeight,
    required this.stateCircleSize,
    required this.buttonHeight,
    required this.headerRowHeight,
    required this.emojiTileSize,
    required this.emojiStateSize,
    required this.borderWidth,
    required this.cardRadius,
    required this.tileRadius,
    required this.skeletonTileRadius,
    required this.snackbarRadius,
    required this.barRadius,
    required this.screenTitle,
    required this.headerAction,
    required this.chipLabel,
    required this.cardTitle,
    required this.cardMeta,
    required this.newLabel,
    required this.body,
    required this.stateTitle,
    required this.stateBody,
    required this.button,
    required this.snackbarMessage,
    required this.snackbarActionText,
    required this.badge,
  });

  final Color primary;
  final Color onPrimary;
  final Color background;
  final Color surface;
  final Color ink;
  final Color muted;
  final Color border;
  final Color skeleton;
  final Color tile;
  final Color tint;
  final Color errorTint;
  final Color error;
  final Color snackbarBg;
  final Color snackbarText;
  final Color snackbarAction;
  final double readOpacity;
  final double chipPadding;
  final double spaceXs;
  final double spaceSm;
  final double spaceMd;
  final double spaceLg;
  final double spaceXl;
  final double tileSize;
  final double skeletonTileSize;
  final double chipHeight;
  final double stateCircleSize;
  final double buttonHeight;
  final double headerRowHeight;
  final double emojiTileSize;
  final double emojiStateSize;
  final double borderWidth;
  final double cardRadius;
  final double tileRadius;
  final double skeletonTileRadius;
  final double snackbarRadius;
  final double barRadius;

  final TextStyle screenTitle;
  final TextStyle headerAction;
  final TextStyle chipLabel;
  final TextStyle cardTitle;
  final TextStyle cardMeta;
  final TextStyle newLabel;
  final TextStyle body;
  final TextStyle stateTitle;
  final TextStyle stateBody;
  final TextStyle button;
  final TextStyle snackbarMessage;
  final TextStyle snackbarActionText;
  final TextStyle badge;

  static const NoticeTokens light = NoticeTokens(
    primary: Color(0xFF0891B2),
    onPrimary: Color(0xFFFFFFFF),
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF1B2230),
    muted: Color(0xFF7D869A),
    border: Color(0xFFDDE2EC),
    skeleton: Color(0xFFDDE2EC),
    tile: Color(0xFFDAEFF3),
    tint: Color(0xFFE6F6FA),
    errorTint: Color(0xFFFBE8E5),
    error: Color(0xFFE5484D),
    snackbarBg: Color(0xFF222A3A),
    snackbarText: Color(0xFFFFFFFF),
    snackbarAction: Color(0xFFFFB86B),
    readOpacity: 0.45,
    chipPadding: 20,
    spaceXs: 4,
    spaceSm: 8,
    spaceMd: 12,
    spaceLg: 16,
    spaceXl: 32,
    tileSize: 48,
    skeletonTileSize: 68,
    chipHeight: 38,
    stateCircleSize: 116,
    buttonHeight: 40,
    headerRowHeight: 48,
    emojiTileSize: 28,
    emojiStateSize: 56,
    borderWidth: 2,
    cardRadius: 20,
    tileRadius: 16,
    skeletonTileRadius: 20,
    snackbarRadius: 14,
    barRadius: 8,
    screenTitle: TextStyle(
      fontSize: 24,
      height: 32 / 24,
      fontWeight: FontWeight.w700,
    ),
    headerAction: TextStyle(
      fontSize: 18,
      height: 24 / 18,
      fontWeight: FontWeight.w600,
    ),
    chipLabel: TextStyle(
      fontSize: 18,
      height: 24 / 18,
      fontWeight: FontWeight.w500,
    ),
    cardTitle: TextStyle(
      fontSize: 20,
      height: 27 / 20,
      fontWeight: FontWeight.w700,
    ),
    cardMeta: TextStyle(
      fontSize: 18,
      height: 22 / 18,
      fontWeight: FontWeight.w400,
    ),
    newLabel: TextStyle(
      fontSize: 19,
      height: 24 / 19,
      fontWeight: FontWeight.w700,
    ),
    body: TextStyle(fontSize: 18, height: 26 / 18, fontWeight: FontWeight.w400),
    stateTitle: TextStyle(
      fontSize: 20,
      height: 27 / 20,
      fontWeight: FontWeight.w700,
    ),
    stateBody: TextStyle(
      fontSize: 18,
      height: 26 / 18,
      fontWeight: FontWeight.w400,
    ),
    button: TextStyle(
      fontSize: 18,
      height: 24 / 18,
      fontWeight: FontWeight.w700,
    ),
    snackbarMessage: TextStyle(
      fontSize: 18,
      height: 22 / 18,
      fontWeight: FontWeight.w400,
    ),
    snackbarActionText: TextStyle(
      fontSize: 18,
      height: 22 / 18,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.5,
    ),
    badge: TextStyle(
      fontSize: 14,
      height: 16 / 14,
      fontWeight: FontWeight.w700,
    ),
  );

  static const NoticeTokens dark = NoticeTokens(
    primary: Color(0xFF22B8D8),
    onPrimary: Color(0xFF0F2530),
    background: Color(0xFF0F2530),
    surface: Color(0xFF14303D),
    ink: Color(0xFFE7F0F3),
    muted: Color(0xFF9FB0BC),
    border: Color(0xFF2A4756),
    skeleton: Color(0xFF234556),
    tile: Color(0xFF1D4252),
    tint: Color(0xFF14303D),
    errorTint: Color(0xFF3A2A2D),
    error: Color(0xFFFF6B70),
    snackbarBg: Color(0xFF2E4452),
    snackbarText: Color(0xFFE7F0F3),
    snackbarAction: Color(0xFFFFB86B),
    readOpacity: 0.45,
    chipPadding: 20,
    spaceXs: 4,
    spaceSm: 8,
    spaceMd: 12,
    spaceLg: 16,
    spaceXl: 32,
    tileSize: 48,
    skeletonTileSize: 68,
    chipHeight: 38,
    stateCircleSize: 116,
    buttonHeight: 40,
    headerRowHeight: 48,
    emojiTileSize: 28,
    emojiStateSize: 56,
    borderWidth: 2,
    cardRadius: 20,
    tileRadius: 16,
    skeletonTileRadius: 20,
    snackbarRadius: 14,
    barRadius: 8,
    screenTitle: TextStyle(
      fontSize: 24,
      height: 32 / 24,
      fontWeight: FontWeight.w700,
    ),
    headerAction: TextStyle(
      fontSize: 18,
      height: 24 / 18,
      fontWeight: FontWeight.w600,
    ),
    chipLabel: TextStyle(
      fontSize: 18,
      height: 24 / 18,
      fontWeight: FontWeight.w500,
    ),
    cardTitle: TextStyle(
      fontSize: 20,
      height: 27 / 20,
      fontWeight: FontWeight.w700,
    ),
    cardMeta: TextStyle(
      fontSize: 18,
      height: 22 / 18,
      fontWeight: FontWeight.w400,
    ),
    newLabel: TextStyle(
      fontSize: 19,
      height: 24 / 19,
      fontWeight: FontWeight.w700,
    ),
    body: TextStyle(fontSize: 18, height: 26 / 18, fontWeight: FontWeight.w400),
    stateTitle: TextStyle(
      fontSize: 20,
      height: 27 / 20,
      fontWeight: FontWeight.w700,
    ),
    stateBody: TextStyle(
      fontSize: 18,
      height: 26 / 18,
      fontWeight: FontWeight.w400,
    ),
    button: TextStyle(
      fontSize: 18,
      height: 24 / 18,
      fontWeight: FontWeight.w700,
    ),
    snackbarMessage: TextStyle(
      fontSize: 18,
      height: 22 / 18,
      fontWeight: FontWeight.w400,
    ),
    snackbarActionText: TextStyle(
      fontSize: 18,
      height: 22 / 18,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.5,
    ),
    badge: TextStyle(
      fontSize: 14,
      height: 16 / 14,
      fontWeight: FontWeight.w700,
    ),
  );

  @override
  NoticeTokens copyWith({
    Color? primary,
    Color? onPrimary,
    Color? background,
    Color? surface,
    Color? ink,
    Color? muted,
    Color? border,
    Color? skeleton,
    Color? tile,
    Color? tint,
    Color? errorTint,
    Color? error,
    Color? snackbarBg,
    Color? snackbarText,
    Color? snackbarAction,
    double? readOpacity,
    double? chipPadding,
    double? spaceXs,
    double? spaceSm,
    double? spaceMd,
    double? spaceLg,
    double? spaceXl,
    double? tileSize,
    double? skeletonTileSize,
    double? chipHeight,
    double? stateCircleSize,
    double? buttonHeight,
    double? headerRowHeight,
    double? emojiTileSize,
    double? emojiStateSize,
    double? borderWidth,
    double? cardRadius,
    double? tileRadius,
    double? skeletonTileRadius,
    double? snackbarRadius,
    double? barRadius,
  }) {
    return NoticeTokens(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      border: border ?? this.border,
      skeleton: skeleton ?? this.skeleton,
      tile: tile ?? this.tile,
      tint: tint ?? this.tint,
      errorTint: errorTint ?? this.errorTint,
      error: error ?? this.error,
      snackbarBg: snackbarBg ?? this.snackbarBg,
      snackbarText: snackbarText ?? this.snackbarText,
      snackbarAction: snackbarAction ?? this.snackbarAction,
      readOpacity: readOpacity ?? this.readOpacity,
      chipPadding: chipPadding ?? this.chipPadding,
      spaceXs: spaceXs ?? this.spaceXs,
      spaceSm: spaceSm ?? this.spaceSm,
      spaceMd: spaceMd ?? this.spaceMd,
      spaceLg: spaceLg ?? this.spaceLg,
      spaceXl: spaceXl ?? this.spaceXl,
      tileSize: tileSize ?? this.tileSize,
      skeletonTileSize: skeletonTileSize ?? this.skeletonTileSize,
      chipHeight: chipHeight ?? this.chipHeight,
      stateCircleSize: stateCircleSize ?? this.stateCircleSize,
      buttonHeight: buttonHeight ?? this.buttonHeight,
      headerRowHeight: headerRowHeight ?? this.headerRowHeight,
      emojiTileSize: emojiTileSize ?? this.emojiTileSize,
      emojiStateSize: emojiStateSize ?? this.emojiStateSize,
      borderWidth: borderWidth ?? this.borderWidth,
      cardRadius: cardRadius ?? this.cardRadius,
      tileRadius: tileRadius ?? this.tileRadius,
      skeletonTileRadius: skeletonTileRadius ?? this.skeletonTileRadius,
      snackbarRadius: snackbarRadius ?? this.snackbarRadius,
      barRadius: barRadius ?? this.barRadius,
      screenTitle: screenTitle,
      headerAction: headerAction,
      chipLabel: chipLabel,
      cardTitle: cardTitle,
      cardMeta: cardMeta,
      newLabel: newLabel,
      body: body,
      stateTitle: stateTitle,
      stateBody: stateBody,
      button: button,
      snackbarMessage: snackbarMessage,
      snackbarActionText: snackbarActionText,
      badge: badge,
    );
  }

  @override
  NoticeTokens lerp(ThemeExtension<NoticeTokens>? other, double t) {
    if (other is! NoticeTokens) {
      return this;
    }
    return NoticeTokens(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      border: Color.lerp(border, other.border, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      tile: Color.lerp(tile, other.tile, t)!,
      tint: Color.lerp(tint, other.tint, t)!,
      errorTint: Color.lerp(errorTint, other.errorTint, t)!,
      error: Color.lerp(error, other.error, t)!,
      snackbarBg: Color.lerp(snackbarBg, other.snackbarBg, t)!,
      snackbarText: Color.lerp(snackbarText, other.snackbarText, t)!,
      snackbarAction: Color.lerp(snackbarAction, other.snackbarAction, t)!,
      readOpacity: _lerpValue(readOpacity, other.readOpacity, t),
      chipPadding: _lerpValue(chipPadding, other.chipPadding, t),
      spaceXs: _lerpValue(spaceXs, other.spaceXs, t),
      spaceSm: _lerpValue(spaceSm, other.spaceSm, t),
      spaceMd: _lerpValue(spaceMd, other.spaceMd, t),
      spaceLg: _lerpValue(spaceLg, other.spaceLg, t),
      spaceXl: _lerpValue(spaceXl, other.spaceXl, t),
      tileSize: _lerpValue(tileSize, other.tileSize, t),
      skeletonTileSize: _lerpValue(skeletonTileSize, other.skeletonTileSize, t),
      chipHeight: _lerpValue(chipHeight, other.chipHeight, t),
      stateCircleSize: _lerpValue(stateCircleSize, other.stateCircleSize, t),
      buttonHeight: _lerpValue(buttonHeight, other.buttonHeight, t),
      headerRowHeight: _lerpValue(headerRowHeight, other.headerRowHeight, t),
      emojiTileSize: _lerpValue(emojiTileSize, other.emojiTileSize, t),
      emojiStateSize: _lerpValue(emojiStateSize, other.emojiStateSize, t),
      borderWidth: _lerpValue(borderWidth, other.borderWidth, t),
      cardRadius: _lerpValue(cardRadius, other.cardRadius, t),
      tileRadius: _lerpValue(tileRadius, other.tileRadius, t),
      skeletonTileRadius: _lerpValue(
        skeletonTileRadius,
        other.skeletonTileRadius,
        t,
      ),
      snackbarRadius: _lerpValue(snackbarRadius, other.snackbarRadius, t),
      barRadius: _lerpValue(barRadius, other.barRadius, t),
      screenTitle: TextStyle.lerp(screenTitle, other.screenTitle, t)!,
      headerAction: TextStyle.lerp(headerAction, other.headerAction, t)!,
      chipLabel: TextStyle.lerp(chipLabel, other.chipLabel, t)!,
      cardTitle: TextStyle.lerp(cardTitle, other.cardTitle, t)!,
      cardMeta: TextStyle.lerp(cardMeta, other.cardMeta, t)!,
      newLabel: TextStyle.lerp(newLabel, other.newLabel, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      stateTitle: TextStyle.lerp(stateTitle, other.stateTitle, t)!,
      stateBody: TextStyle.lerp(stateBody, other.stateBody, t)!,
      button: TextStyle.lerp(button, other.button, t)!,
      snackbarMessage: TextStyle.lerp(
        snackbarMessage,
        other.snackbarMessage,
        t,
      )!,
      snackbarActionText: TextStyle.lerp(
        snackbarActionText,
        other.snackbarActionText,
        t,
      )!,
      badge: TextStyle.lerp(badge, other.badge, t)!,
    );
  }
}

extension NoticeTokensBuildContext on BuildContext {
  NoticeTokens get tokens =>
      Theme.of(this).extension<NoticeTokens>() ?? NoticeTokens.light;
}
