import 'package:material_ui/material_ui.dart';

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
      _crossFadeStateShowFirst = !_crossFadeStateShowFirst;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _crossFade,
      child: AnimatedCrossFade(
        duration: const Duration(milliseconds: 350),
        crossFadeState: _crossFadeStateShowFirst
            ? CrossFadeState.showFirst
            : CrossFadeState.showSecond,
        firstChild: const _CrossFadeCard(
          color: Colors.deepPurple,
          label: 'Wisata Candi',
        ),
        secondChild: const _CrossFadeCard(
          color: Colors.teal,
          label: 'Jelajahi Sejarah',
        ),
      ),
    );
  }
}

class _CrossFadeCard extends StatelessWidget {
  const _CrossFadeCard({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      color: color,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 20),
      ),
    );
  }
}
