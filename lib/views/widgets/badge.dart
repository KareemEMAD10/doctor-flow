import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class Badge extends StatelessWidget {
  final Widget child;
  final int value;
  final Color color;

  const Badge({
    super.key,
    required this.child,
    required this.value,
    this.color = AppColors.error,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        child,
        if (value > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(2.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: color,
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                value > 99 ? '99+' : value.toString(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textLight,
                ),
              ),
            ),
          )
      ],
    );
  }
}