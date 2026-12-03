import 'dart:math' as math;

import 'package:flutter/material.dart';

class ThrownCard extends StatefulWidget {
  const ThrownCard({
    super.key,
    required this.seed,
    required this.exiting,
    required this.shakeToken,
    required this.child,
  });

  final int seed;
  final bool exiting;
  final int shakeToken;
  final Widget child;

  @override
  State<ThrownCard> createState() => _ThrownCardState();
}

class _ThrownCardState extends State<ThrownCard> with TickerProviderStateMixin {
  late final AnimationController _in = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 640),
  );
  late final AnimationController _out = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  );
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  );

  late final double _fromX;
  late final double _fromY;
  late final double _fromTurn;
  late final double _restTurn;
  late final double _exitTurn;

  @override
  void initState() {
    super.initState();
    final random = math.Random(widget.seed);
    final side = random.nextBool() ? 1.0 : -1.0;
    _fromX = side * (1.0 + random.nextDouble() * 0.5);
    _fromY = -0.35 + random.nextDouble() * 0.7;
    _fromTurn = side * (0.5 + random.nextDouble() * 0.6);
    _restTurn = (random.nextDouble() - 0.5) * 0.08;
    _exitTurn = -side * (0.3 + random.nextDouble() * 0.4);
    _in.forward();
  }

  @override
  void didUpdateWidget(covariant ThrownCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.exiting && !oldWidget.exiting) {
      _out.forward(from: 0);
    }
    if (widget.shakeToken != oldWidget.shakeToken) {
      _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _in.dispose();
    _out.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite ? constraints.maxWidth : 360.0;
        final height =
            constraints.maxHeight.isFinite ? constraints.maxHeight : 420.0;
        return AnimatedBuilder(
          animation: Listenable.merge([_in, _out, _shake]),
          child: widget.child,
          builder: (context, child) {
            final entry = Curves.easeOutBack.transform(_in.value);
            final inverse = 1 - entry;
            final leave = Curves.easeIn.transform(_out.value);
            final shakeDx =
                math.sin(_shake.value * math.pi * 6) * 14 * (1 - _shake.value);
            final turn = _fromTurn * inverse + _restTurn * entry + _exitTurn * leave;
            final opacity = math.min(1.0, _in.value * 3) * (1 - leave);
            return Opacity(
              opacity: opacity,
              child: Transform.translate(
                offset: Offset(
                  _fromX * width * inverse + shakeDx,
                  _fromY * height * inverse - leave * height * 0.8,
                ),
                child: Transform.rotate(angle: turn, child: child),
              ),
            );
          },
        );
      },
    );
  }
}
