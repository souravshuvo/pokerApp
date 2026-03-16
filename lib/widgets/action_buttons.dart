import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/game_models.dart';
import '../utils/app_theme.dart';

class ActionButtons extends StatelessWidget {
  final VoidCallback onFold;
  final VoidCallback onCheck;
  final VoidCallback onCall;
  final VoidCallback onRaise;
  final VoidCallback onAllIn;
  final PlayerModel? myPlayer;
  final int currentMaxBet;

  const ActionButtons({
    super.key,
    required this.onFold,
    required this.onCheck,
    required this.onCall,
    required this.onRaise,
    required this.onAllIn,
    this.myPlayer,
    required this.currentMaxBet,
  });

  @override
  Widget build(BuildContext context) {
    final myBet = myPlayer?.currentBet ?? 0;
    final callAmount = currentMaxBet - myBet;
    final canCheck = callAmount <= 0;

    return Container(
      color: AppTheme.cardBg,
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.flash_on, color: AppTheme.primaryGreen, size: 14),
              const SizedBox(width: 4),
              Text(
                "Your Turn!",
                style: GoogleFonts.lato(
                    color: AppTheme.primaryGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 13),
              ),
              const Spacer(),
              Text(
                'Your chips: ${myPlayer?.chips ?? 0}',
                style: GoogleFonts.lato(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              // Fold
              Expanded(
                child: _ActionButton(
                  label: 'FOLD',
                  color: const Color(0xFFB71C1C),
                  icon: Icons.clear,
                  onTap: onFold,
                ),
              ),
              const SizedBox(width: 8),
              // Check or Call
              Expanded(
                child: canCheck
                    ? _ActionButton(
                        label: 'CHECK',
                        color: AppTheme.chipBlue,
                        icon: Icons.check,
                        onTap: onCheck,
                      )
                    : _ActionButton(
                        label: 'CALL $callAmount',
                        color: AppTheme.chipBlue,
                        icon: Icons.phone,
                        onTap: onCall,
                      ),
              ),
              const SizedBox(width: 8),
              // Raise
              Expanded(
                child: _ActionButton(
                  label: 'RAISE',
                  color: AppTheme.primaryGreen,
                  icon: Icons.trending_up,
                  onTap: onRaise,
                ),
              ),
              const SizedBox(width: 8),
              // All In
              Expanded(
                child: _ActionButton(
                  label: 'ALL IN',
                  color: AppTheme.gold,
                  textColor: Colors.black,
                  icon: Icons.local_fire_department,
                  onTap: onAllIn,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;
  final IconData icon;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.color,
    this.textColor = Colors.white,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: textColor, size: 18),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.lato(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
