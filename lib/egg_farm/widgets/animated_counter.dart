import 'package:flutter/material.dart';

class AnimatedCounter extends StatelessWidget {
  final num value;
  final TextStyle? style;
  final Duration duration;
  final String prefix;
  final String suffix;
  final bool isDecimal;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 1200),
    this.prefix = '',
    this.suffix = '',
    this.isDecimal = false,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: value.toDouble()),
      duration: duration,
      curve: Curves.fastOutSlowIn,
      builder: (context, val, child) {
        String formattedVal;
        if (isDecimal) {
          formattedVal = val.toStringAsFixed(2);
        } else {
          formattedVal = val.round().toString();
        }
        return Text('$prefix$formattedVal$suffix', style: style);
      },
    );
  }
}
