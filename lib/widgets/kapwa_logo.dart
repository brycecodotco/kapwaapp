import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class KapwaLogo extends StatelessWidget {
  final double size;
  const KapwaLogo({super.key, this.size = 60});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryBrown, AppColors.caramel],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBrown.withAlpha(65),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'K',
            style: TextStyle(
              fontSize: size * 0.5,
              fontWeight: FontWeight.w800,
              color: AppColors.surface,
            ),
          ),
          Positioned(
            right: size * 0.14,
            top: size * 0.14,
            child: Icon(
              Icons.handshake_rounded,
              size: size * 0.22,
              color: AppColors.goldenTan,
            ),
          ),
        ],
      ),
    );
  }
}