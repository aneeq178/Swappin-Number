import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:swappin_numbers/constants/colors.dart';

class CustomLoadingIndicator extends StatelessWidget {
  final double size;
  final Color? color;
  const CustomLoadingIndicator({super.key, required this.size, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(8.0.r),
      child: Center(
          child: LoadingAnimationWidget.stretchedDots(
        color: color ?? AppColors.primaryButtonColor,
        size: size.w,
      )),
    );
  }
}
