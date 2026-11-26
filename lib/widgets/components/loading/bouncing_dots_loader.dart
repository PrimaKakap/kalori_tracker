//lib/widgets/components/loading/bouncing_dots_loader.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';

class BouncingDotsLoader extends StatefulWidget {
  final Color? color;
  final double dotSize;
  final double spacing;
  final double bounceHeight;
  final String? label;

  const BouncingDotsLoader({
    super.key,
    this.color,
    this.dotSize = 10,
    this.spacing = 8,
    this.bounceHeight = 10,
    this.label,
  });

  @override
  State<BouncingDotsLoader> createState() => _BouncingDotsLoaderState();
}

class _BouncingDotsLoaderState extends State<BouncingDotsLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _calculateOffset(double progress, int index) {
    // Menggeser fase tiap titik agar loncat bergantian (. o .)
    final double start = index * 0.18;
    final double end = start + 0.55;
    if (progress < start || progress > end) return 0.0;

    final double normalized = (progress - start) / (end - start);
    return math.sin(normalized * math.pi);
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = widget.color ?? Theme.of(context).colorScheme.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.dotSize + widget.bounceHeight + 4,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(3, (index) {
                  final wave = _calculateOffset(_controller.value, index);
                  final translateY = -widget.bounceHeight * wave;
                  final scale = 0.85 + (0.3 * wave);

                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: widget.spacing / 2),
                    child: Transform.translate(
                      offset: Offset(0, translateY),
                      child: Transform.scale(
                        scale: scale,
                        child: Container(
                          width: widget.dotSize,
                          height: widget.dotSize,
                          decoration: BoxDecoration(
                            color: activeColor.withValues(alpha: 0.45 + (0.55 * wave)),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ),
        if (widget.label != null) ...[
          const SizedBox(height: 8),
          Text(
            widget.label!,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ],
    );
  }
}

/// Overlay non-destruktif agar daftar di belakang tidak hilang/nge-blink saat CRUD
class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;
  final String? label;

  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        IgnorePointer(
          ignoring: !isLoading,
          child: AnimatedOpacity(
            opacity: isLoading ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            child: Container(
              color: Colors.black.withValues(alpha: 0.18),
              alignment: Alignment.center,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: BouncingDotsLoader(label: label),
              ),
            ),
          ),
        ),
      ],
    );
  }
}