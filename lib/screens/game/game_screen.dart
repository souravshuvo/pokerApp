import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/game_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/game_models.dart';
import '../../utils/app_theme.dart';
import '../../widgets/playing_card_widget.dart';
import '../../widgets/player_seat.dart';
import '../../widgets/action_buttons.dart';
import '../../widgets/timer_widget.dart';
import '../../widgets/raise_dialog.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final game = context.read<GameProvider>();
      if (game.winnerMessage != null) {
        _showWinnerDialog(game.winnerMessage!);
      }
    });
  }

  void _showWinnerDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🏆', style: TextStyle(fontSize: 60)),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                    color: AppTheme.gold, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<GameProvider>().clearWinnerMessage();
            },
            child: const Text('Continue', style: TextStyle(color: AppTheme.primaryGreen)),
          ),
        ],
      ),
    );
  }

  void _onRaise() async {
    final game = context.read<GameProvider>();
    final myPlayer = game.myPlayer;
    if (myPlayer == null) return;

    final amount = await showDialog<int>(
      context: context,
      builder: (_) => RaiseDialog(
        minRaise: (game.currentTable?.bigBlind ?? 20) * 2,
        maxRaise: myPlayer.chips,
        currentBet: game.currentTable?.players
                .map((p) => p.currentBet)
                .reduce((a, b) => a > b ? a : b) ??
            0,
      ),
    );

    if (amount != null) game.raise(amount);
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final auth = context.watch<AuthProvider>();
    final table = game.currentTable;

    // Listen for winner
    if (game.winnerMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showWinnerDialog(game.winnerMessage!);
      });
    }

    return WillPopScope(
      onWillPop: () async {
        game.leaveTable();
        return true;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0A1A0D),
        body: SafeArea(
          child: Column(
            children: [
              // Top bar
              Container(
                color: AppTheme.cardBg,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white70),
                      onPressed: () {
                        game.leaveTable();
                        Navigator.of(context).pop();
                      },
                    ),
                    Expanded(
                      child: Text(
                        table?.name ?? 'Poker Table',
                        style: GoogleFonts.playfairDisplay(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (table != null) ...[
                      Text(
                        'SB: ${table.smallBlind}  BB: ${table.bigBlind}',
                        style: GoogleFonts.lato(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Text('🪙', style: TextStyle(fontSize: 12)),
                          const SizedBox(width: 4),
                          Text(
                            '${auth.user?.chips ?? 0}',
                            style: GoogleFonts.lato(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Stack(
                  children: [
                    // Poker table background
                    CustomPaint(
                      painter: _TablePainter(),
                      child: Container(),
                    ),

                    if (table == null)
                      const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: AppTheme.primaryGreen),
                            SizedBox(height: 16),
                            Text('Joining table...',
                                style: TextStyle(color: Colors.white54)),
                          ],
                        ),
                      )
                    else
                      _buildTableContent(table, game),
                  ],
                ),
              ),

              // Action buttons
              if (table != null && game.isMyTurn)
                ActionButtons(
                  onFold: game.fold,
                  onCheck: game.check,
                  onCall: game.call,
                  onRaise: _onRaise,
                  onAllIn: game.allIn,
                  myPlayer: game.myPlayer,
                  currentMaxBet: table.players
                      .map((p) => p.currentBet)
                      .fold(0, (a, b) => a > b ? a : b),
                )
              else if (table != null)
                Container(
                  color: AppTheme.cardBg,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.hourglass_bottom,
                          color: Colors.white38, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Waiting for your turn...',
                        style: GoogleFonts.lato(color: Colors.white38),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTableContent(GameTable table, GameProvider game) {
    final size = MediaQuery.of(context).size;
    final centerX = size.width / 2;
    final centerY = (size.height - 200) / 2;

    return Stack(
      children: [
        // Pot display
        Positioned(
          top: centerY - 60,
          left: centerX - 60,
          width: 120,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.gold.withOpacity(0.5)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('🪙', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 4),
                    Text(
                      'POT: ${table.pot}',
                      style: GoogleFonts.lato(
                          color: AppTheme.gold,
                          fontWeight: FontWeight.bold,
                          fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Community cards
        Positioned(
          top: centerY - 10,
          left: centerX - (table.communityCards.length * 35),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: table.communityCards
                .map((card) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: PlayingCardWidget(card: card, width: 48, height: 68),
                    ))
                .toList(),
          ),
        ),

        // Phase label
        Positioned(
          top: centerY + 75,
          left: 0,
          right: 0,
          child: Center(
            child: Text(
              table.phase.name.toUpperCase(),
              style: GoogleFonts.lato(
                  color: Colors.white38,
                  fontSize: 11,
                  letterSpacing: 2),
            ),
          ),
        ),

        // Timer for current player
        if (game.isMyTurn)
          Positioned(
            top: centerY + 95,
            left: 0,
            right: 0,
            child: Center(child: TimerWidget(timeLeft: game.timeLeft)),
          ),

        // Player seats
        ...List.generate(table.maxPlayers, (i) {
          final player = table.players.where((p) => p.seatIndex == i).firstOrNull;
          final angle = (2 * 3.14159 * i / table.maxPlayers) - 3.14159 / 2;
          final rx = centerX - 50;
          final ry = centerY - 60;
          final x = centerX + rx * 0.85 * (angle == -3.14159 / 2 ? 0 : _cos(angle)) - 40;
          final y = centerY + ry * 0.75 * _sin(angle) - 40;

          return Positioned(
            left: x,
            top: y,
            child: PlayerSeat(
              seatIndex: i,
              player: player,
              isMyPlayer: player?.id == game.myPlayerId,
              dealerIndex: table.dealerIndex,
            ),
          );
        }),
      ],
    );
  }

  double _cos(double angle) => _sin(angle + 3.14159 / 2);
  double _sin(double angle) {
    // Simple sin approximation using dart:math
    return (angle < 0 ? -1 : 1) * _sinPositive(angle.abs() % (2 * 3.14159265));
  }

  double _sinPositive(double angle) {
    if (angle > 3.14159265) return -_sinPositive(angle - 3.14159265);
    if (angle > 3.14159265 / 2) return _sinPositive(3.14159265 - angle);
    return angle - (angle * angle * angle) / 6 + (angle * angle * angle * angle * angle) / 120;
  }
}

class _TablePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rx = size.width * 0.42;
    final ry = size.height * 0.38;

    // Outer shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 2 + 30, height: ry * 2 + 30),
      shadowPaint,
    );

    // Table rim
    final rimPaint = Paint()
      ..color = const Color(0xFF4A2C0A)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 2 + 20, height: ry * 2 + 20),
      rimPaint,
    );

    // Table felt
    final feltPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF2D6A4F),
          const Color(0xFF1B4332),
          const Color(0xFF081C15),
        ],
      ).createShader(Rect.fromCenter(center: center, width: rx * 2, height: ry * 2));
    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 2, height: ry * 2),
      feltPaint,
    );

    // Table inner line
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 1.8, height: ry * 1.8),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
