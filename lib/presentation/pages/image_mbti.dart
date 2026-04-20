import 'package:flutter/material.dart';

class ImageMbti extends StatefulWidget {
  String mbtiType;
   ImageMbti({super.key, required this.mbtiType});

  @override
  State<ImageMbti> createState() => _ImageMbtiState();
}

class _ImageMbtiState extends State<ImageMbti> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mbtiType),
      ),
      body: Center(
        child: Image.asset("assets/images/${widget.mbtiType.toLowerCase()}.png", width: MediaQuery.of(context).size.width * 0.7, fit: BoxFit.contain),
    ));
  }
}