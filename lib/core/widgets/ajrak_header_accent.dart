import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AjrakHeaderAccent extends StatelessWidget {
  final double height;

  const AjrakHeaderAccent({super.key, this.height = 6.0});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryNavy,
            AppColors.ajrakRed,
            AppColors.secondaryTeal,
            AppColors.ajrakRed,
            AppColors.primaryNavy,
          ],
          stops: [0.0, 0.25, 0.5, 0.75, 1.0],
        ),
      ),
    );
  }
}
