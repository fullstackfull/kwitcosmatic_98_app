import 'package:flutter/material.dart';
import 'package:syriapharmacy/theme/experience/experience.dart';
import 'package:syriapharmacy/theme/experience/experience_contract.dart';

/// What the fifteen colours of a theme look like in the garden at night.
///
/// The server writes the contract's own colour wherever a merchant chose none, so a colour that is
/// still the contract's is drawn as the garden has it, and a colour a merchant chose is drawn as
/// they chose it.
abstract final class GardenPalette {
  static const Map<String, String> _day = {
    'on_accent': '#14224D',
    'background': '#E8E1FD',
    'surface': '#F3F9FD',
    'surface_alt': '#E8E3FB',
    'text': '#10204F',
    'muted_text': '#644B84',
    'border': '#DCD6EB',
    'highlight': '#E2B3F6',
    'success': '#0B634E',
    'warning': '#764506',
    'error': '#921A3F',
    'glass_tint': '#F5F7FF',
  };

  static const Map<String, String> _night = {
    'primary': '#EBC8FA',
    'on_primary': '#14224D',
    'on_accent': '#14224D',
    'background': '#0B0F27',
    'surface': '#132046',
    'surface_alt': '#2F2F75',
    'muted_text': '#B9A8CC',
    'border': '#303266',
    'highlight': '#E2B3F6',
    'success': '#04E0BC',
    'warning': '#F5CF8B',
    'error': '#F7ACC1',
    'glass_tint': '#102660',
  };

  /// Whether the merchant left [role] as the contract has it.
  static bool isUsual(
      ExperiencePalette asked, Brightness brightness, String role) {
    final usual = ExperienceContract.groups[brightness.name]![role]!;
    return asked.word(role) == usual.fallback;
  }

  static ExperiencePalette of(Experience experience, Brightness brightness) {
    final asked = experience.palette(brightness);
    final garden = brightness == Brightness.dark ? _night : _day;
    return asked.replacing({
      for (final MapEntry(key: role, value: colour) in garden.entries)
        if (isUsual(asked, brightness, role)) role: colour,
    });
  }
}

/// The light of the garden at night: everything a surface, a lamp or a figure is painted with that
/// a theme has no name for. What a merchant chose of the theme's own colours is carried into it.
@immutable
class GardenColors {
  const GardenColors._({
    required this.ground,
    required this.lightAbove,
    required this.lightBelow,
    required this.pane,
    required this.paneOver,
    required this.edgeLit,
    required this.edge,
    required this.line,
    required this.strongLine,
    required this.fill,
    required this.strongFill,
    required this.shade,
    required this.secondInk,
    required this.sand,
    required this.sandBright,
    required this.sandText,
    required this.before,
    required this.rest,
    required this.good,
    required this.goodBright,
    required this.goodFill,
    required this.leaf,
    required this.leafBright,
    required this.back,
    required this.backFill,
    required this.warningFill,
    required this.lamp,
    required this.lampInk,
    required this.lampGlow,
    required this.lampCard,
    required this.lampCardInk,
    required this.heat,
    required this.chart,
  });

  factory GardenColors.of(Experience experience, Brightness brightness) {
    final asked = experience.palette(brightness);
    final palette = GardenPalette.of(experience, brightness);
    bool isUsual(String role) => GardenPalette.isUsual(asked, brightness, role);
    final garden = brightness == Brightness.dark ? _night : _day;
    final isDark = brightness == Brightness.dark;

    final sand = isUsual('accent')
        ? null
        : _Readable(palette.accent, on: palette.surface, ink: palette.text);
    final lampCard = isUsual('accent')
        ? garden.lampCard
        : _lampOf(palette.accent, share: .5);

    return garden._with(
      ground: isUsual('background') ? null : _groundOf(palette.background),
      lightAbove: isUsual('accent')
          ? null
          : isDark
              ? palette.accent.withValues(alpha: .14)
              : Color.lerp(palette.accent, Colors.white, .55)!
                  .withValues(alpha: .7),
      lightBelow: isUsual('primary')
          ? null
          : isDark
              ? Color.lerp(palette.primary, Colors.black, .45)!
                  .withValues(alpha: .24)
              : Color.lerp(palette.primary, Colors.white, .65)!
                  .withValues(alpha: .6),
      leaf: isUsual('primary')
          ? null
          : isDark
              ? palette.primary
              : Color.lerp(palette.primary, Colors.white, .3),
      leafBright: isUsual('primary') ? null : palette.primary,
      pane: isUsual('surface')
          ? null
          : [
              for (final share in isDark ? [.62, .72, .8] : [.96, .88, .84])
                palette.surface.withValues(alpha: share),
            ],
      paneOver: isUsual('surface') ? null : palette.surface,
      sand: sand?.asMark,
      sandText: sand?.asText,
      sandBright: sand?.asText,
      lamp: isUsual('primary')
          ? isDark
              ? lampCard
              : null
          : _lampOf(palette.primary, share: .18),
      lampInk: palette.onPrimary,
      lampGlow: isUsual('primary') && isUsual('accent')
          ? null
          : (isDark ? palette.accent : palette.primary).withValues(alpha: .34),
      lampCard: lampCard,
      lampCardInk: palette.onAccent,
    );
  }

  /// The gradient a page stands on, from its top to its foot.
  final List<Color> ground;

  /// The two fields of light on it: the lamp above, the leaves below.
  final Color lightAbove;
  final Color lightBelow;

  /// A pane of the garden, from its top to its foot; and one that lies over others.
  final List<Color> pane;
  final Color paneOver;

  /// The upper edge of a pane under the ceiling's lamp, and of one further down.
  final Color edgeLit;
  final Color edge;
  final Color line;
  final Color strongLine;
  final Color fill;
  final Color strongFill;

  /// The shade a pane throws.
  final Color shade;

  /// Words between the ink and the quiet ones.
  final Color secondInk;

  final Color sand;
  final Color sandBright;
  final Color sandText;

  /// The period before and everything else, beside the one that is chosen.
  final Color before;
  final Color rest;

  final Color good;
  final Color goodBright;
  final Color goodFill;

  /// The living colour of the shop, in which its stages are lit and what grows on them is drawn. It says nothing: what arrived or was
  /// saved is [good].
  final Color leaf;
  final Color leafBright;

  /// What went back, failed or was called off, and nothing else: a rose and never an alarm.
  final Color back;
  final Color backFill;
  final Color warningFill;

  /// What is lit: the button that leads, the chosen place of the bar.
  final LinearGradient lamp;
  final Color lampInk;
  final Color lampGlow;

  /// The one card of a screen that is a lamp itself, the same by day and by night.
  final LinearGradient lampCard;
  final Color lampCardInk;

  /// From nothing to the most, in six steps.
  final List<Color> heat;

  /// Kinds side by side in a chart, always in this order.
  final List<Color> chart;

  static const Alignment _lampFrom = Alignment(-.5, -.87);
  static const Alignment _lampTo = Alignment(.5, .87);

  static const LinearGradient _sandLamp = LinearGradient(
    begin: _lampFrom,
    end: _lampTo,
    colors: [Color(0xFFF7E8FD), Color(0xFFE2B3F6), Color(0xFFD693F2)],
    stops: [0, .46, 1],
  );

  static const GardenColors _day = GardenColors._(
    ground: [Color(0xFFF4F8FD), Color(0xFFEAE2FC), Color(0xFFE9E2FC)],
    lightAbove: Color(0xE6F5E0FE),
    lightBelow: Color(0xB8D3BDEF),
    pane: [Color(0xF0FFFFFF), Color(0xD1F5F9FE), Color(0xC7F4F7FD)],
    paneOver: Color(0xFFF5F7FF),
    edgeLit: Color(0xFFFFFFFF),
    edge: Color(0xE6FFFFFF),
    line: Color(0x1C132662),
    strongLine: Color(0x38132662),
    fill: Color(0x0E132662),
    strongFill: Color(0x1A132662),
    shade: Color(0x6B3E2A9F),
    secondInk: Color(0xFF443C79),
    sand: Color(0xFFB34EDB),
    sandBright: Color(0xFF9C39C0),
    sandText: Color(0xFF7B279F),
    before: Color(0xFFB86ACC),
    rest: Color(0xFF917CA7),
    good: Color(0xFF117961),
    goodBright: Color(0xFF0D5B48),
    goodFill: Color(0xFFD9F2EB),
    leaf: Color(0xFF983DD2),
    leafBright: Color(0xFF6A2AB7),
    back: Color(0xFFBB315A),
    backFill: Color(0xFFFCE1E9),
    warningFill: Color(0xFFFBEBC9),
    lamp: LinearGradient(
      begin: _lampFrom,
      end: _lampTo,
      colors: [Color(0xFF9128D3), Color(0xFF5829B2), Color(0xFF13265E)],
      stops: [0, .48, 1],
    ),
    lampInk: Color(0xFFE8EFFE),
    lampGlow: Color(0x577725C4),
    lampCard: _sandLamp,
    lampCardInk: Color(0xFF14224D),
    heat: [
      Color(0x0D132662), Color(0xFFE7E2FB), Color(0xFFD3BAEE), //
      Color(0xFFBF81E7), Color(0xFF9847D1), Color(0xFF3F2AA0),
    ],
    chart: [
      Color(0xFF8E22CC), Color(0xFF2488E5), Color(0xFFD9559B), //
      Color(0xFFB5830F), Color(0xFF16927A), Color(0xFFC4532F),
    ],
  );

  static const GardenColors _night = GardenColors._(
    ground: [Color(0xFF0B1026), Color(0xFF0B0F26), Color(0xFF0E1634)],
    lightAbove: Color(0x24D693F2),
    lightBelow: Color(0x389541D4),
    pane: [Color(0x5C5F36A2), Color(0x75132760), Color(0x8F111D42)],
    paneOver: Color(0xFF15234D),
    edgeLit: Color(0xB3F5DDFF),
    edge: Color(0x2BE3D6FA),
    line: Color(0x1FDFD3F1),
    strongLine: Color(0x3DDFD3F1),
    fill: Color(0x12E4D5FA),
    strongFill: Color(0x24E4D5FA),
    shade: Color(0xD9000000),
    secondInk: Color(0xFFD8D1E7),
    sand: Color(0xFFE2B4F6),
    sandBright: Color(0xFFF6E9FD),
    sandText: Color(0xFFEBC8FA),
    before: Color(0xFFAB6CBC),
    rest: Color(0xFF8F70AA),
    good: Color(0xFF1BC7A5),
    goodBright: Color(0xFF9AEFDC),
    goodFill: Color(0xFF134134),
    leaf: Color(0xFFD499FD),
    leafBright: Color(0xFFE8D8FF),
    back: Color(0xFFF49DB5),
    backFill: Color(0xFF5B1029),
    warningFill: Color(0xFF223767),
    lamp: _sandLamp,
    lampInk: Color(0xFF14224D),
    lampGlow: Color(0x57E2B3F6),
    lampCard: _sandLamp,
    lampCardInk: Color(0xFF14224D),
    heat: [
      Color(0x0EE4D5FA), Color(0xFF332E86), Color(0xFF742FBA), //
      Color(0xFFAC60DA), Color(0xFFD7A7FF), Color(0xFFE9E2FD),
    ],
    chart: [
      Color(0xFFA252DC), Color(0xFF479DFE), Color(0xFFC370AB), //
      Color(0xFFBE902F), Color(0xFF3BAE9E), Color(0xFFCB6E57),
    ],
  );

  /// A merchant's own page with the same fall of light the garden has.
  static List<Color> _groundOf(Color background) => [
        Color.lerp(
            background, Colors.white, isDarkColor(background) ? .03 : .3)!,
        background,
        Color.lerp(
            background, Colors.black, isDarkColor(background) ? .16 : .035)!,
      ];

  static LinearGradient _lampOf(Color colour, {required double share}) =>
      LinearGradient(
        begin: _lampFrom,
        end: _lampTo,
        colors: [
          Color.lerp(colour, Colors.white, share)!,
          Color.lerp(colour, Colors.white, share * .4)!,
          colour,
        ],
        stops: const [0, .48, 1],
      );

  GardenColors _with({
    List<Color>? ground,
    Color? lightAbove,
    Color? lightBelow,
    Color? leaf,
    Color? leafBright,
    List<Color>? pane,
    Color? paneOver,
    Color? sand,
    Color? sandBright,
    Color? sandText,
    LinearGradient? lamp,
    Color? lampInk,
    Color? lampGlow,
    LinearGradient? lampCard,
    Color? lampCardInk,
  }) =>
      GardenColors._(
        ground: ground ?? this.ground,
        lightAbove: lightAbove ?? this.lightAbove,
        lightBelow: lightBelow ?? this.lightBelow,
        pane: pane ?? this.pane,
        paneOver: paneOver ?? this.paneOver,
        edgeLit: edgeLit,
        edge: edge,
        line: line,
        strongLine: strongLine,
        fill: fill,
        strongFill: strongFill,
        shade: shade,
        secondInk: secondInk,
        sand: sand ?? this.sand,
        sandBright: sandBright ?? this.sandBright,
        sandText: sandText ?? this.sandText,
        before: before,
        rest: rest,
        good: good,
        goodBright: goodBright,
        goodFill: goodFill,
        leaf: leaf ?? this.leaf,
        leafBright: leafBright ?? this.leafBright,
        back: back,
        backFill: backFill,
        warningFill: warningFill,
        lamp: lamp ?? this.lamp,
        lampInk: lampInk ?? this.lampInk,
        lampGlow: lampGlow ?? this.lampGlow,
        lampCard: lampCard ?? this.lampCard,
        lampCardInk: lampCardInk ?? this.lampCardInk,
        heat: heat,
        chart: chart,
      );
}

/// A merchant's colour brought towards the ink until it can be read on [on].
class _Readable {
  const _Readable(this.colour, {required this.on, required this.ink});

  final Color colour;
  final Color on;
  final Color ink;

  Color get asMark => _reaching(3);
  Color get asText => _reaching(4.5);

  Color _reaching(double contrast) => [
        for (double share = 0; share < 1; share += .1)
          Color.lerp(colour, ink, share)!,
      ].firstWhere((candidate) => contrastOf(candidate, on) >= contrast,
          orElse: () => ink);
}
