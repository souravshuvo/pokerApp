import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/game_models.dart';
import '../utils/app_theme.dart';
import 'playing_card_widget.dart';

class PlayerSeat extends StatelessWidget {
  final int seatIndex;
  final PlayerModel? player;
  final bool isMyPlayer;
  final int? dealerIndex;

  const PlayerSeat({
    super.key,
    required this.seatIndex,
    this.player,
    this.isMyPlayer = false,
    this.dealerIndex,
  });

  @override
  Widget build(BuildContext context) {
    final isDealer = dealerIndex == seatIndex;

    if (player == null) {
      return _EmptySeat(seatIndex: seatIndex);
    }

    final isFolded = player!.status == PlayerStatus.folded;
    final isActive = player!.isCurrentTurn;

    return SizedBox(
      width: 80,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Cards above player
          if (player!.cards.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: player!.cards
                  .map((c) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        child: PlayingCardWidget(card: c, width: 28, height: 40),
                      ))
                  .toList(),
            ),
          const SizedBox(height: 4),

          // Player avatar
          Stack(
            alignment: Alignment.center,
            children: [
              // Active turn glow
              if (isActive)
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryGreen.withOpacity(0.6),
                        blurRadius: 16,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: isMyPlayer
                        ? [const Color(0xFF1A6B3C), const Color(0xFF0D3B20)]
                        : [const Color(0xFF2C3E6B), const Color(0xFF1A2547)],
                  ),
                  border: Border.all(
                    color: isActive
                        ? AppTheme.primaryGreen
                        : isMyPlayer
                            ? AppTheme.gold
                            : Colors.white24,
                    width: isActive ? 2.5 : 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    player!.username.isNotEmpty ? player!.username[0].toUpperCase() : '?',
                    style: GoogleFonts.playfairDisplay(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              if (isFolded)
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withOpacity(0.6),
                  ),
                  child: const Center(
                    child: Text('✗', style: TextStyle(color: Colors.red, fontSize: 20)),
                  ),
                ),
              // Dealer button
              if (isDealer)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.gold,
                    ),
                    child: const Center(
                      child: Text('D',
                          style: TextStyle(
                              color: Colors.black,
                              fontSize: 9,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),

          // Player name
          Text(
            player!.username.length > 8
                ? '${player!.username.substring(0, 7)}…'
                : player!.username,
            style: GoogleFonts.lato(
              color: isMyPlayer ? AppTheme.gold : Colors.white70,
              fontSize: 10,
              fontWeight: isMyPlayer ? FontWeight.bold : FontWeight.normal,
            ),
            textAlign: TextAlign.center,
          ),

          // Chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '🪙 ${player!.chips}',
              style: GoogleFonts.lato(color: Colors.white70, fontSize: 9),
            ),
          ),

          // Current bet
          if (player!.currentBet > 0)
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.primaryGreen.withOpacity(0.5)),
              ),
              child: Text(
                'Bet: ${player!.currentBet}',
                style: GoogleFonts.lato(color: AppTheme.primaryGreen, fontSize: 9),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptySeat extends StatelessWidget {
  final int seatIndex;
  const _EmptySeat({required this.seatIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.05),
        border: Border.all(color: Colors.white12, width: 1),
      ),
      child: const Center(
        child: Icon(Icons.add, color: Colors.white24, size: 20),
      ),
    );
  }
}
