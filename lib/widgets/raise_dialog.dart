import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_theme.dart';

class RaiseDialog extends StatefulWidget {
  final int minRaise;
  final int maxRaise;
  final int currentBet;

  const RaiseDialog({
    super.key,
    required this.minRaise,
    required this.maxRaise,
    required this.currentBet,
  });

  @override
  State<RaiseDialog> createState() => _RaiseDialogState();
}

class _RaiseDialogState extends State<RaiseDialog> {
  late double _value;

  @override
  void initState() {
    super.initState();
    _value = widget.minRaise.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('Raise',
          style: GoogleFonts.playfairDisplay(
              color: AppTheme.gold, fontWeight: FontWeight.bold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('🪙 ${_value.toInt()}',
              style: GoogleFonts.playfairDisplay(
                  color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Slider(
            value: _value,
            min: widget.minRaise.toDouble(),
            max: widget.maxRaise.toDouble(),
            activeColor: AppTheme.primaryGreen,
            inactiveColor: Colors.white12,
            onChanged: (v) => setState(() => _value = v),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Min: ${widget.minRaise}',
                  style: GoogleFonts.lato(color: Colors.white38, fontSize: 11)),
              Text('Max: ${widget.maxRaise}',
                  style: GoogleFonts.lato(color: Colors.white38, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 12),
          // Quick buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final label in ['2x', '3x', 'Pot'])
                GestureDetector(
                  onTap: () {
                    setState(() {
                      if (label == '2x') _value = (widget.currentBet * 2).toDouble().clamp(widget.minRaise.toDouble(), widget.maxRaise.toDouble());
                      if (label == '3x') _value = (widget.currentBet * 3).toDouble().clamp(widget.minRaise.toDouble(), widget.maxRaise.toDouble());
                      if (label == 'Pot') _value = (widget.currentBet * 4).toDouble().clamp(widget.minRaise.toDouble(), widget.maxRaise.toDouble());
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppTheme.primaryGreen),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(label,
                        style: GoogleFonts.lato(
                            color: AppTheme.primaryGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ),
                ),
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
          child: const Text('Raise'),
        ),
      ],
    );
  }
}
