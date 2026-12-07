import 'package:flutter/material.dart';
class AnimatedCrossFadeWidget extends StatefulWidget {
  const AnimatedCrossFadeWidget({super.key});
  @override
  State<AnimatedCrossFadeWidget> createState() =>
    _AnimatedCrossFadeWidgetState();
}
class _AnimatedCrossFadeWidgetState extends State<AnimatedCrossFadeWidget> {

  bool _crossFadeStateShowFirst = true;
  void _crossFade() {
  setState(() {
  _crossFadeStateShowFirst = _crossFadeStateShowFirst ? false : true;
  });
 }
 @override
 Widget build(BuildContext context) {
    return const Placeholder();
 }
}