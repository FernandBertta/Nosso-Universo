import 'package:flutter/material.dart';

/// Fundo com foto em tela cheia e película escura para manter a legibilidade.
class CosmicPhotoBackground extends StatelessWidget {
  final Widget child;
  final String imagePath;
  final double overlayOpacity;

  const CosmicPhotoBackground({
    super.key,
    required this.child,
    this.imagePath = 'assets/logo.png',
    this.overlayOpacity = 0.62,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          imagePath,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            if (imagePath != 'assets/logo.png') {
              return Image.asset(
                'assets/logo.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const ColoredBox(color: Color(0xFF07090F)),
              );
            }
            return const ColoredBox(color: Color(0xFF07090F));
          },
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.black.withValues(alpha: overlayOpacity),
                const Color(0xFF0B0E14)
                    .withValues(alpha: (overlayOpacity + 0.14).clamp(0.0, 1.0)),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        child,
      ],
    );
  }
}
