import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:syriapharmacy/utill/custom_themes.dart';

class LaunchTransitionWidget extends StatefulWidget {
  const LaunchTransitionWidget({
    super.key,
    this.appReady,
    this.onFinished,
    this.wordmark = '',
  });

  final Future<void>? appReady;
  final VoidCallback? onFinished;
  final String wordmark;

  @override
  State<LaunchTransitionWidget> createState() => _LaunchTransitionWidgetState();
}

class _T {
  static const int reveal = 650;
  static const int handover = 250;
  static const int minimumOnScreen = 600;

  static const double bgEnd = 50 / reveal;
  static const double settleEnd = 300 / reveal;
  static const double glowStart = 60 / reveal;
  static const double glowEnd = 360 / reveal;

  static const double coverEnd = 150 / handover;
  static const double textFadeEnd = 120 / handover;
  static const double butterflyEnd = 200 / handover;
  static const double glowExitStart = 50 / handover;
}

class _LaunchTransitionWidgetState extends State<LaunchTransitionWidget>
    with TickerProviderStateMixin {
  static const Curve _brandCurve = Cubic(0.22, 0.61, 0.36, 1);

  late final AnimationController _reveal;
  late final AnimationController _handover;
  late final AnimationController _breathe;

  final DateTime _startedAt = DateTime.now();
  bool _ready = false;
  bool _handoverStarted = false;
  bool _finished = false;

  bool get _reducedMotion =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  @override
  void initState() {
    super.initState();
    _reveal = AnimationController(
        vsync: this, duration: const Duration(milliseconds: _T.reveal));
    _handover = AnimationController(
        vsync: this, duration: const Duration(milliseconds: _T.handover));
    _breathe = AnimationController(
        vsync: this, duration: const Duration(seconds: 4));

    _handover.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_finished) {
        _finished = true;
        widget.onFinished?.call();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
    _listenForReady();
  }

  void _begin() {
    if (!mounted) return;
    if (_reducedMotion) {
      _reveal.value = 1;
      _maybeHandover();
      return;
    }
    _reveal.forward().whenComplete(() {
      if (!mounted) return;
      _breathe.repeat(reverse: true);
      _maybeHandover();
    });
  }

  Future<void> _listenForReady() async {
    if (widget.appReady != null) {
      await widget.appReady;
    }
    if (!mounted) return;
    _ready = true;
    _maybeHandover();
  }

  void _maybeHandover() {
    if (!_ready || _handoverStarted || !mounted) return;

    final int elapsed = DateTime.now().difference(_startedAt).inMilliseconds;
    final int remaining = _T.minimumOnScreen - elapsed;
    if (remaining > 0) {
      Future.delayed(Duration(milliseconds: remaining), _maybeHandover);
      return;
    }

    _handoverStarted = true;
    _breathe.stop();
    if (_reducedMotion) {
      _handover.duration = const Duration(milliseconds: 200);
    }
    _handover.forward();
  }

  @override
  void dispose() {
    _reveal.dispose();
    _handover.dispose();
    _breathe.dispose();
    super.dispose();
  }

  double _interval(double value, double begin, double end, {Curve? curve}) {
    if (end <= begin) return value >= end ? 1 : 0;
    final double t = ((value - begin) / (end - begin)).clamp(0.0, 1.0);
    return (curve ?? _brandCurve).transform(t);
  }

  Offset _restCentre(Size size) => Offset(size.width * 0.50, size.height * 0.45);

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final double topInset = MediaQuery.paddingOf(context).top;

    // جلب لون الخلفية الرئيسي من الثيم (سواء كان Dark أو Light)
    final Color bgColor = Theme.of(context).scaffoldBackgroundColor;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // إعداد التدرجات والتدرج اللوني بناءً على لون الخلفية الرئيسي
    final Color flatColor = bgColor;
    final List<Color> coverColors = [bgColor, bgColor, bgColor];
    final List<Color> headerColors = [bgColor, bgColor];

    // تحديد لون النص والتوهج ليتناسب مع النمط
    final Color accentColor = isDark ? Colors.white : const Color(0xFF7B2350);
    final Color progressTrackColor = isDark ? Colors.white24 : const Color(0xFFE2E8F0);

    final double butterflyRest = size.width * 0.55; // 55% من عرض الشاشة
    const double butterflyHeader = 30.0;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return AnimatedBuilder(
      animation: Listenable.merge([_reveal, _handover, _breathe]),
      child: null,
      builder: (context, _) {
        final double r = _reveal.value;
        final double h = _handover.value;

        final double coverFade = _interval(r, 0, _T.bgEnd, curve: Curves.linear);
        final double headerFade = _interval(h, 0, _T.coverEnd);
        final double blockHeight = size.height -
            (size.height - (topInset + 132)) * _brandCurve.transform(h.clamp(0.0, 1.0));

        final double settle = _interval(r, 0, _T.settleEnd);
        final Offset restCentre = _restCentre(size);
        final double headerX =
        isRtl ? size.width - 14 - butterflyHeader / 2 : 14 + butterflyHeader / 2;
        final Offset headerCentre =
        Offset(headerX, topInset + 12 + butterflyHeader / 2);
        final double toHeader = _interval(h, 0, _T.butterflyEnd);
        final Offset centre = Offset.lerp(restCentre, headerCentre, toHeader)!;

        final double settleScale = _reducedMotion ? 1 : 0.94 + 0.06 * settle;
        final double butterflySize = butterflyRest * settleScale +
            (butterflyHeader - butterflyRest * settleScale) * toHeader;
        final double butterflyOpacity = _reducedMotion ? 1 : 0.92 + 0.08 * settle;

        final double glowIn = _reducedMotion
            ? 0.30
            : 0.30 * _interval(r, _T.glowStart, _T.glowEnd, curve: Curves.easeOut);
        final double breathing = (_breathe.isAnimating && !_handoverStarted)
            ? 0.34 - 0.12 * Curves.easeInOut.transform(_breathe.value)
            : glowIn;
        final double glowOpacity =
            (r >= 1 && !_reducedMotion ? breathing : glowIn) *
                (1 - _interval(h, _T.glowExitStart, 1, curve: Curves.easeOut));
        final double glowRise =
            -40 * _interval(h, _T.glowExitStart, 1, curve: Curves.easeOut);

        final double textFade = 1 - _interval(h, 0, _T.textFadeEnd, curve: Curves.easeIn);

        return Stack(children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: blockHeight,
            child: Stack(fit: StackFit.expand, children: [
              ColoredBox(color: flatColor),
              Opacity(
                opacity: coverFade,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: const Alignment(-0.42, -0.91),
                      end: const Alignment(0.42, 0.91),
                      colors: coverColors,
                      stops: const [0.0, 0.6, 1.0],
                    ),
                  ),
                ),
              ),
              Opacity(
                opacity: headerFade,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: const Alignment(-0.64, -0.77),
                      end: const Alignment(0.64, 0.77),
                      colors: headerColors,
                    ),
                  ),
                ),
              ),
            ]),
          ),

          // Glow Effect
          Positioned(
            left: centre.dx - butterflyRest * 0.64,
            top: centre.dy - butterflyRest * 0.64 + glowRise,
            width: butterflyRest * 1.28,
            height: butterflyRest * 1.28,
            child: IgnorePointer(
              child: Opacity(
                opacity: glowOpacity.clamp(0.0, 1.0),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        accentColor.withOpacity(0.3),
                        accentColor.withOpacity(0.0),
                      ],
                      stops: const [0.0, 0.68],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Logo Image with flutter_animate effects
          Positioned(
            left: centre.dx - butterflySize / 2,
            top: centre.dy - butterflySize / 2,
            width: butterflySize,
            height: butterflySize,
            child: Opacity(
              opacity: butterflyOpacity.clamp(0.0, 1.0),
              child: Image.asset(
                'assets/images/logo_splash.png',
                fit: BoxFit.contain,
                width: butterflySize,
                height: butterflySize,
              )
                  .animate()
                  .fadeIn(duration: 850.ms, curve: Curves.easeOut)
                  .scale(
                begin: const Offset(0.55, 0.55),
                end: const Offset(1.0, 1.0),
                duration: 1100.ms,
                curve: Curves.easeOutBack,
              )
                  .blurXY(
                begin: 12,
                end: 0,
                duration: 900.ms,
                curve: Curves.easeOutCubic,
              )
                  .then(delay: 200.ms)
                  .shimmer(
                duration: 1300.ms,
                color: Colors.white.withOpacity(0.65),
                angle: 45 * (3.14159 / 180),
              ),
            ),
          ),

          // Wordmark Text (إذا وجد)
          if (widget.wordmark.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              top: restCentre.dy + butterflyRest / 2 + 10,
              child: Opacity(
                opacity: textFade.clamp(0.0, 1.0),
                child: Text(
                  widget.wordmark,
                  textAlign: TextAlign.center,
                  style: tajawalHeavy.copyWith(
                      fontSize: size.width * 0.0615,
                      color: accentColor),
                ),
              ),
            ),

          // Linear Progress Indicator with flutter_animate
          if (!_handoverStarted)
            Positioned(
              left: 0,
              right: 0,
              top: restCentre.dy + (butterflyRest / 2) + (widget.wordmark.isNotEmpty ? 50 : 20),
              child: Center(
                child: Opacity(
                  opacity: textFade.clamp(0.0, 1.0),
                  child: SizedBox(
                    width: 50,
                    height: 4,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        backgroundColor: progressTrackColor,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(
                    delay: 1100.ms,
                    duration: 650.ms,
                    curve: Curves.easeOut,
                  )
                      .slideY(
                    begin: 0.7,
                    end: 0,
                    delay: 1100.ms,
                    duration: 650.ms,
                    curve: Curves.easeOutCubic,
                  ),
                ),
              ),
            ),
        ]);
      },
    );
  }
}