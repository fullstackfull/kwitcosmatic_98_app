// Written by scripts/brand/apply.php from brand/brand.json. Do not edit.
import 'dart:ui' show Color;

/// A drawing of the brand: its file, how wide it is to its height, and how wide it stands at
/// the least by the guide of the brand.
typedef BrandDrawing = ({String file, double shape, double least});

/// Who this shop is: its name, its letters, its logo and the ground it opens on.
abstract final class AuraIdentity {
  static const String nameInArabic = 'صيدلية الكويت';
  static const String nameInEnglish = 'Pharmacy KW';

  /// The name on a page in [languageCode].
  static String nameIn(String? languageCode) =>
      languageCode == 'ar' ? nameInArabic : nameInEnglish;

  /// The letters of a page in Arabic and of one in English, as pubspec.yaml calls them, and
  /// the words a theme of the server knows them by.
  static const String arabicLetters = 'Rubik';
  static const String latinLetters = 'Figtree';
  static const String arabicLettersId = 'rubik';
  static const String latinLettersId = 'figtree';

  /// The whole logo and the small sign, for a pale ground and for a dark one.
  static const BrandDrawing logoOnLight = (
    file: 'assets/images/aura-logo-on-light.png',
    shape: 1.643,
    least: 96,
  );
  static const BrandDrawing logoOnDark = (
    file: 'assets/images/aura-logo-on-dark.png',
    shape: 1.516,
    least: 96,
  );
  static const BrandDrawing signOnLight = (
    file: 'assets/images/aura-monogram-on-light.png',
    shape: 1.455,
    least: 0,
  );
  static const BrandDrawing signOnDark = (
    file: 'assets/svg/aura-monogram-on-dark.svg',
    shape: 1.438,
    least: 0,
  );

  /// The name in words, where not even the sign has the room it asks for.
  static const Color inkOnLight = Color(0xFF141336);
  static const Color inkOnDark = Color(0xFFF4F8FE);

  /// The ground the app opens on, the same on the launch screens of Android and iOS, and
  /// whether the logo for a dark ground stands on it.
  static const Color launchGround = Color(0xFFF4F8FE);
  static const bool isLaunchDark = false;
}
