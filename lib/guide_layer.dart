import 'package:flutter/material.dart';

import 'theme.dart';

/// Куда ставить крупную подсказку на экране.
enum GuideHintAlign { top, center, bottom }

/// ═══════════════════════════════════════════════════════════════════
///  СЛОЙ ОБУЧЕНИЯ  ·  палец-курсор + крупная подсказка
///  • Палец плавно едет к нужной кнопке и «нажимает» её: сжимается
///    и пускает золотую волну.
///  • Подсказка — крупным жирным текстом сверху, по центру или снизу.
///  • Слой ПРОЗРАЧЕН для касаний: замерщик в любой момент может
///    нажать сам, обучение не блокирует приложение.
/// ═══════════════════════════════════════════════════════════════════
class GuideLayer extends StatefulWidget {
  const GuideLayer({
    super.key,
    required this.visible,
    required this.hint,
    this.hintAlign = GuideHintAlign.bottom,
    this.target,
    this.pressing = false,
  });

  /// Показывать слой вообще.
  final bool visible;

  /// Текст подсказки (крупный, капсом).
  final String hint;

  /// Где стоит подсказка.
  final GuideHintAlign hintAlign;

  /// Куда едет палец — глобальные координаты точки нажатия.
  final Offset? target;

  /// Палец «нажимает» (сжимается + волна).
  final bool pressing;

  @override
  State<GuideLayer> createState() => _GuideLayerState();
}

class _GuideLayerState extends State<GuideLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 850))
      ..repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) return const SizedBox.shrink();
    return IgnorePointer(
      child: Stack(
        children: [
          if (widget.target != null) _finger(widget.target!),
          _hint(),
        ],
      ),
    );
  }

  /// Палец плавно едет к точке нажатия (TweenAnimationBuilder сам
  /// анимирует от прошлой позиции к новой).
  Widget _finger(Offset target) {
    return Positioned.fill(
      child: TweenAnimationBuilder<Offset>(
        tween: Tween<Offset>(begin: target, end: target),
        duration: const Duration(milliseconds: 720),
        curve: Curves.easeInOutCubic,
        builder: (context, pos, _) => Stack(
          children: [
            Positioned(
              left: pos.dx - 40,
              top: pos.dy - 40,
              child: _fingerBody(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fingerBody() {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, __) {
        final p = widget.pressing ? _pulse.value : 0.0;
        return SizedBox(
          width: 80,
          height: 80,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Волна-отклик при нажатии.
              if (widget.pressing)
                Container(
                  width: 34 + 46 * p,
                  height: 34 + 46 * p,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.gold.withOpacity(0.34 * (1 - p)),
                  ),
                ),
              AnimatedScale(
                scale: widget.pressing ? 0.84 : 1.0,
                duration: const Duration(milliseconds: 160),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.goldGradient,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gold.withOpacity(0.55),
                        blurRadius: 20,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.touch_app_rounded,
                      size: 27, color: AppColors.navy900),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Крупная подсказка в тёмной карточке с золотой рамкой.
  Widget _hint() {
    final align = widget.hintAlign == GuideHintAlign.top
        ? Alignment.topCenter
        : widget.hintAlign == GuideHintAlign.center
            ? Alignment.center
            : Alignment.bottomCenter;
    return Align(
      alignment: align,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 74, 16, 96),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.25),
                end: Offset.zero,
              ).animate(a),
              child: child,
            ),
          ),
          child: Container(
            key: ValueKey<String>(widget.hint),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            decoration: BoxDecoration(
              color: const Color(0xFF0A1220).withOpacity(0.94),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.gold.withOpacity(0.75)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withOpacity(0.22),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Text(
              widget.hint,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.25,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
