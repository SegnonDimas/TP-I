import 'package:flutter/material.dart';

class AppText extends StatefulWidget {
  String text;
  double? fontSize;
  FontWeight? fontWeight;
  String? fontFamily;
  Color? color;
  TextAlign? textAlign;
  List<Shadow>? shadows;

  AppText({super.key,
    required this.text,
    this.fontSize,
    this.fontWeight,
    this.fontFamily,
    this.color,
    this.textAlign,
    this.shadows,
  });

  @override
  State<AppText> createState() => _AppTextState();
}

class _AppTextState extends State<AppText> {
  @override
  Widget build(BuildContext context) {
    return Text(
      widget.text,
      textAlign: widget.textAlign,

      style: TextStyle(
        fontSize: widget.fontSize,
        fontWeight: widget.fontWeight,
        fontFamily: widget.fontFamily ?? 'PoppinsMedium',
        color: widget.color,
        shadows: widget.shadows,
      ),

    );
  }
}