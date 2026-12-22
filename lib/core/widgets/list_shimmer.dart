import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Sliding gray bars shown while a list is still loading.
class ListShimmer extends StatefulWidget {
  const ListShimmer({super.key, this.rows = 4, this.showStats = false});

  final int rows;
  final bool showStats;

  @override
  State<ListShimmer> createState() => _ListShimmerState();
}

class _ListShimmerState extends State<ListShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double slide = -1.4 + (_controller.value * 2.8);
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (Rect bounds) {
            return LinearGradient(
              begin: Alignment(slide, 0),
              end: Alignment(slide + 0.9, 0),
              colors: const <Color>[
                AppColors.statusFill,
                AppColors.surface,
                AppColors.statusFill,
              ],
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: Column(
        children: <Widget>[
          if (widget.showStats) ...<Widget>[
            const Row(
              children: <Widget>[
                Expanded(child: _ShimmerBar(height: 64, radius: 12)),
                SizedBox(width: 10),
                Expanded(child: _ShimmerBar(height: 64, radius: 12)),
              ],
            ),
            const SizedBox(height: 12),
          ],
          DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: <Widget>[
                  for (var index = 0; index < widget.rows; index++) ...<Widget>[
                    if (index > 0) const SizedBox(height: 16),
                    const Row(
                      children: <Widget>[
                        _ShimmerBar(width: 32, height: 32, radius: 16),
                        SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              _ShimmerBar(width: 140, height: 14),
                              SizedBox(height: 8),
                              _ShimmerBar(width: 88, height: 12),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShimmerBar extends StatelessWidget {
  const _ShimmerBar({this.width, this.height = 14, this.radius = 8});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.statusFill,
          borderRadius: BorderRadius.all(Radius.circular(radius)),
        ),
      ),
    );
  }
}
