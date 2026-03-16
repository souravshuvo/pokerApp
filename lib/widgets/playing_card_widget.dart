import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/game_models.dart';
import '../utils/app_theme.dart';

class PlayingCardWidget extends StatelessWidget {
  final PlayingCard card;
  final double width;
  final double height;

  const PlayingCardWidget({
    super.key,
    required this.card,
    this.width = 56,
    this.height = 80,
  });

  @override
  Widget build(BuildContext context) {
    if (!card.faceUp) {
      return _buildCardBack();
    }
    return _buildCardFront();
  }

  Widget _buildCardFront() {
    final color = card.isRed ? AppTheme.chipRed : Colors.black87;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 6,
            offset: const Offset(2, 3),
          ),
        ],
        border: Border.all(color: Colors.white60, width: 0.5),
      ),
      child: Stack(
        children: [
          // Top left
          Positioned(
            top: 3,
            left: 5,
            child: Column(
              children: [
                Text(
                  card.displayValue,
                  style: GoogleFonts.lato(
                    color: color,
                    fontSize: width * 0.25,
                    fontWeight: FontWeight.bold,
                    height: 1.1,
                  ),
                ),
                Text(
                  card.suitSymbol,
                  style: TextStyle(
                    color: color,
                    fontSize: width * 0.2,
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ),
          // Center suit
          Center(
            child: Text(
              card.suitSymbol,
              style: TextStyle(
                color: color,
                fontSize: width * 0.45,
              ),
            ),
          ),
          // Bottom right (flipped)
          Positioned(
            bottom: 3,
            right: 5,
            child: RotatedBox(
              quarterTurns: 2,
              child: Column(
                children: [
                  Text(
                    card.displayValue,
                    style: GoogleFonts.lato(
                      color: color,
                      fontSize: width * 0.25,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    card.suitSymbol,
                    style: TextStyle(
                      color: color,
                      fontSize: width * 0.2,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardBack() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A237E), Color(0xFF283593)],
        ),
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 6,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      child: CustomPaint(painter: _CardBackPainter()),
    );
  }
}

class _CardBackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final spacing = size.width / 4;
    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
