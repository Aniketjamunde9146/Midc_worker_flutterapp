import 'package:flutter/material.dart';

class DotLoader extends StatefulWidget {
  final Color color;
  final double size;

  const DotLoader({
    super.key, 
    this.color = Colors.blue, // Default color
    this.size = 8.0,          // Default dot size
  });

  @override
  State<DotLoader> createState() => _DotLoaderState();
}

class _DotLoaderState extends State<DotLoader> with SingleTickerProviderStateMixin {
  late AnimationController _dotController;

  @override
  void initState() {
    super.initState();
    // Initialize the controller here so the widget is self-contained
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(); // Makes it loop forever
  }

  @override
  void dispose() {
    _dotController.dispose(); // Important: cleanup to prevent memory leaks
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _dotController,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min, // Takes only as much space as needed
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (i) {
            // Math for the staggered "wave" effect
            final t = ((_dotController.value - i * 0.2) % 1.0);
            final scale = 0.6 + 0.4 * (1 - (2 * t - 1).abs());
            
            return Transform.scale(
              scale: scale,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  color: widget.color, 
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}