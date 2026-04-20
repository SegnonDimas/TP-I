import 'package:flutter/material.dart';

import 'package:psycho_app/presentation/widgets/app_text.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_gradients.dart';

class AppButton extends StatefulWidget {
  final double? height;
  final double? width;
  final Color? backgroundColor;
  final Color? textColor;
  final Color borderColor;
  final double? fontSize;
  final String text;
  final Function()? onTap;
  final bool useGradient;

  const AppButton({
    super.key,
    this.height,
    this.width,
    this.backgroundColor,
    this.textColor,
    this.borderColor = Colors.transparent,
    required this.text,
    this.fontSize,
    this.onTap,
    this.useGradient = true,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        alignment: Alignment.center,
        width: widget.width ?? MediaQuery.of(context).size.width * 0.9,
        height: widget.height ?? MediaQuery.of(context).size.height * 0.06,
        decoration: BoxDecoration(
          color: !widget.useGradient ? (widget.backgroundColor ?? AppColors.primaryColor) : null,
          gradient: widget.useGradient && widget.onTap != null ? AppGradients.primaryGradient : null,
          border: Border.all(color: widget.borderColor),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryColor.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: AppText(
          text: widget.text,
          textAlign: TextAlign.center,
          color: widget.textColor ?? AppColors.white,
          fontSize: widget.fontSize ?? 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
