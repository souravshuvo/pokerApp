import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/game_models.dart';
import '../utils/app_theme.dart';

class BuyInDialog extends StatefulWidget {
  final GameTable table;
  final int userChips;

  const BuyInDialog({super.key, required this.table, required this.userChips});

  @override
  State<BuyInDialog> createState() => _BuyInDialogState();
}

class _BuyInDialogState extends State<BuyInDialog> {
  late double _value;

  @override
  void initState() {
    super.initState();
    _value = widget.table.minBuyIn.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final maxBuy = widget.userChips < widget.table.maxBuyIn
        ? widget.userChips.toDouble()
        : widget.table.maxBuyIn.toDouble();

    return AlertDialog(
      backgroundColor: AppTheme.cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('Buy In',
          style: GoogleFonts.playfairDisplay(
              color: AppTheme.gold, fontWeight: FontWeight.bold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Select your buy-in amount',
              style: GoogleFonts.lato(color: Colors.white54)),
          const SizedBox(height: 24),
          Text(
            '🪙 ${_value.toInt()}',
            style: GoogleFonts.playfairDisplay(
                color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Slider(
            value: _value,
            min: widget.table.minBuyIn.toDouble(),
            max: maxBuy,
            divisions: ((maxBuy - widget.table.minBuyIn) / widget.table.bigBlind)
                .floor()
                .clamp(1, 100),
            activeColor: AppTheme.primaryGreen,
            inactiveColor: Colors.white12,
            onChanged: (v) => setState(() => _value = v),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Min: ${widget.table.minBuyIn}',
                  style: GoogleFonts.lato(color: Colors.white38, fontSize: 11)),
              Text('Max: ${maxBuy.toInt()}',
                  style: GoogleFonts.lato(color: Colors.white38, fontSize: 11)),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel', style: TextStyle(color: Colors.white38)),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(_value.toInt()),
          child: const Text('Sit Down'),
        ),
      ],
    );
  }
}
