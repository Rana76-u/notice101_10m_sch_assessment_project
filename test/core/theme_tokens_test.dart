import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/theme/contrast.dart';
import 'package:notice_101/core/theme/notice_tokens.dart';
import 'package:notice_101/core/theme/theme_data.dart';

void main() {
  test('light and dark token snapshot', () {
    expect(NoticeTokens.light.primary, const Color(0xFF0891B2));
    expect(NoticeTokens.light.onPrimary, const Color(0xFFFFFFFF));
    expect(NoticeTokens.light.background, const Color(0xFFFFFFFF));
    expect(NoticeTokens.light.surface, const Color(0xFFFFFFFF));
    expect(NoticeTokens.light.ink, const Color(0xFF1B2230));
    expect(NoticeTokens.light.muted, const Color(0xFF7D869A));
    expect(NoticeTokens.light.border, const Color(0xFFDDE2EC));
    expect(NoticeTokens.light.skeleton, const Color(0xFFDDE2EC));
    expect(NoticeTokens.light.tile, const Color(0xFFDAEFF3));
    expect(NoticeTokens.light.tint, const Color(0xFFE6F6FA));
    expect(NoticeTokens.light.errorTint, const Color(0xFFFBE8E5));
    expect(NoticeTokens.light.error, const Color(0xFFE5484D));
    expect(NoticeTokens.light.snackbarBg, const Color(0xFF222A3A));
    expect(NoticeTokens.light.snackbarText, const Color(0xFFFFFFFF));
    expect(NoticeTokens.light.snackbarAction, const Color(0xFFFFB86B));
    expect(NoticeTokens.light.readOpacity, 0.45);

    expect(NoticeTokens.dark.primary, const Color(0xFF22B8D8));
    expect(NoticeTokens.dark.onPrimary, const Color(0xFF0F2530));
    expect(NoticeTokens.dark.background, const Color(0xFF0F2530));
    expect(NoticeTokens.dark.surface, const Color(0xFF14303D));
    expect(NoticeTokens.dark.ink, const Color(0xFFE7F0F3));
    expect(NoticeTokens.dark.muted, const Color(0xFF9FB0BC));
    expect(NoticeTokens.dark.border, const Color(0xFF2A4756));
    expect(NoticeTokens.dark.skeleton, const Color(0xFF234556));
    expect(NoticeTokens.dark.tile, const Color(0xFF1D4252));
    expect(NoticeTokens.dark.tint, const Color(0xFF14303D));
    expect(NoticeTokens.dark.errorTint, const Color(0xFF3A2A2D));
    expect(NoticeTokens.dark.error, const Color(0xFFFF6B70));
    expect(NoticeTokens.dark.snackbarBg, const Color(0xFF2E4452));
    expect(NoticeTokens.dark.snackbarText, const Color(0xFFE7F0F3));
    expect(NoticeTokens.dark.snackbarAction, const Color(0xFFFFB86B));
    expect(NoticeTokens.dark.readOpacity, 0.45);
  });

  test('spacing, sizes, radii, and typography snapshot', () {
    const tokens = NoticeTokens.light;
    expect(tokens.spaceXs, 4);
    expect(tokens.spaceSm, 8);
    expect(tokens.spaceMd, 12);
    expect(tokens.spaceLg, 16);
    expect(tokens.spaceXl, 32);
    expect(tokens.tileSize, 48);
    expect(tokens.skeletonTileSize, 68);
    expect(tokens.chipHeight, 38);
    expect(tokens.stateCircleSize, 116);
    expect(tokens.buttonHeight, 40);
    expect(tokens.headerRowHeight, 48);
    expect(tokens.emojiTileSize, 28);
    expect(tokens.emojiStateSize, 56);
    expect(tokens.borderWidth, 2);
    expect(tokens.cardRadius, 20);
    expect(tokens.tileRadius, 16);
    expect(tokens.skeletonTileRadius, 20);
    expect(tokens.snackbarRadius, 14);
    expect(tokens.barRadius, 8);
    expect(tokens.chipPadding, 20);

    expect(tokens.screenTitle.fontSize, 24);
    expect(tokens.screenTitle.height, 32 / 24);
    expect(tokens.cardTitle.fontSize, 20);
    expect(tokens.cardTitle.height, 27 / 20);
    expect(tokens.cardMeta.fontSize, 18);
    expect(tokens.cardMeta.height, 22 / 18);
  });

  test('theme builders expose matching NoticeTokens', () {
    final light = noticeLightTheme();
    final dark = noticeDarkTheme();

    expect(light.extension<NoticeTokens>(), NoticeTokens.light);
    expect(dark.extension<NoticeTokens>(), NoticeTokens.dark);
    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
  });

  test('contrast helper documents the muted-on-white exception', () {
    final ratio = contrastRatio(
      const Color(0xFF7D869A),
      const Color(0xFFFFFFFF),
    );

    expect(ratio, closeTo(3.65, 0.05));
  });

  test('dark text and state tokens meet the documented contrast targets', () {
    expect(
      contrastRatio(NoticeTokens.dark.ink, NoticeTokens.dark.background),
      greaterThanOrEqualTo(12),
    );
    expect(
      contrastRatio(NoticeTokens.dark.muted, NoticeTokens.dark.background),
      greaterThanOrEqualTo(7),
    );
    expect(
      contrastRatio(NoticeTokens.dark.muted, NoticeTokens.dark.surface),
      greaterThanOrEqualTo(6),
    );
    expect(
      contrastRatio(NoticeTokens.dark.primary, NoticeTokens.dark.background),
      greaterThanOrEqualTo(6),
    );
    expect(
      contrastRatio(
        NoticeTokens.dark.snackbarText,
        NoticeTokens.dark.snackbarBg,
      ),
      greaterThanOrEqualTo(8),
    );
    expect(
      contrastRatio(
        NoticeTokens.dark.snackbarAction,
        NoticeTokens.dark.snackbarBg,
      ),
      greaterThanOrEqualTo(5),
    );
  });
}
