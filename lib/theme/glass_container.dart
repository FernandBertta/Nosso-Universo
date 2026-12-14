import 'dart:ui';

import 'package:flutter/material.dart';

/// Contêiner com efeito glassmorphism reutilizável nas telas de autenticação.
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double padding;
  final double borderRadius;

  const GlassContainer({
    super.key,
    required this.child,
    this.padding = 30.0,
    this.borderRadius = 25.0,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 30,
                spreadRadius: -5,
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
