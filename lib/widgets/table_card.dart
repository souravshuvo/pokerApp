import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/game_models.dart';
import '../utils/app_theme.dart';

class TableCard extends StatelessWidget {
  final GameTable table;
  final VoidCallback onJoin;

  const TableCard({super.key, required this.table, required this.onJoin});

  @override
  Widget build(BuildContext context) {
    final isFull = table.currentPlayers >= table.maxPlayers;
    final occupancy = table.currentPlayers / table.maxPlayers;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            // Header
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isFull
                      ? [Colors.grey.shade800, Colors.grey.shade900]
                      : [
                          AppTheme.tableGreen.withOpacity(0.8),
                          AppTheme.darkGreen,
                        ],
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Text('🃏', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      table.name,
                      style: GoogleFonts.playfairDisplay(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isFull ? Colors.red : AppTheme.primaryGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isFull ? 'FULL' : 'OPEN',
                      style: GoogleFonts.lato(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Details
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      _InfoChip(label: 'SB', value: '${table.smallBlind}'),
                      const SizedBox(width: 8),
                      _InfoChip(label: 'BB', value: '${table.bigBlind}'),
                      const SizedBox(width: 8),
                      _InfoChip(
                          label: 'Min Buy-in', value: '${table.minBuyIn}'),
                      const Spacer(),
                      GestureDetector(
                        onTap: isFull ? null : onJoin,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            gradient: isFull
                                ? null
                                : const LinearGradient(
                                    colors: [
                                      AppTheme.primaryGreen,
                                      AppTheme.darkGreen,
                                    ],
                                  ),
                            color: isFull ? Colors.white12 : null,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isFull ? 'Full' : 'Join',
                            style: GoogleFonts.lato(
                              color: isFull ? Colors.white38 : Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Occupancy bar
                  Row(
                    children: [
                      Text(
                        '${table.currentPlayers}/${table.maxPlayers} players',
                        style: GoogleFonts.lato(
                            color: Colors.white54, fontSize: 11),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: occupancy,
                            backgroundColor: Colors.white12,
                            color: isFull
                                ? Colors.red
                                : occupancy > 0.7
                                    ? Colors.orange
                                    : AppTheme.primaryGreen,
                            minHeight: 6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label, value;
  const _InfoChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(label,
              style:
                  GoogleFonts.lato(color: Colors.white38, fontSize: 9)),
          Text(value,
              style: GoogleFonts.lato(
                  color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }
}
