import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../models/game_models.dart';
import '../../utils/app_theme.dart';
import '../auth/login_screen.dart';
import '../game/game_screen.dart';
import '../wallet/wallet_screen.dart';
import '../../widgets/table_card.dart';
import '../../widgets/buy_in_dialog.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GameProvider>().fetchTables();
      context.read<WalletProvider>().fetchBalance();
      final user = context.read<AuthProvider>().user;
      if (user != null) {
        context.read<GameProvider>().setPlayerId(user.id);
      }
    });
  }

  void _onJoinTable(GameTable table) async {
    final auth = context.read<AuthProvider>();
    if ((auth.user?.chips ?? 0) < table.minBuyIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Not enough chips! Minimum buy-in: ${table.minBuyIn}'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final buyIn = await showDialog<int>(
      context: context,
      builder: (_) => BuyInDialog(table: table, userChips: auth.user?.chips ?? 0),
    );

    if (buyIn != null && mounted) {
      context.read<GameProvider>().joinTable(table.id, buyIn);
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const GameScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final game = context.watch<GameProvider>();
    final wallet = context.watch<WalletProvider>();

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      appBar: AppBar(
        backgroundColor: AppTheme.cardBg,
        elevation: 0,
        title: Text(
          'POKER ROYAL',
          style: GoogleFonts.playfairDisplay(
            color: AppTheme.gold,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        actions: [
          // Chips balance
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const WalletScreen()),
            ),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Text('🪙', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 4),
                  Text(
                    '${auth.user?.chips ?? wallet.chips}',
                    style: GoogleFonts.lato(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.person_outline, color: Colors.white70),
            onSelected: (v) async {
              if (v == 'logout') {
                await auth.logout();
                if (mounted) {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                }
              } else if (v == 'wallet') {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const WalletScreen()),
                );
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'profile',
                child: Text(auth.user?.username ?? 'Player'),
              ),
              const PopupMenuItem(value: 'wallet', child: Text('Wallet')),
              const PopupMenuItem(value: 'logout', child: Text('Logout')),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => game.fetchTables(),
        color: AppTheme.primaryGreen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header stats
            Container(
              color: AppTheme.cardBg,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _StatChip(
                    icon: '👤',
                    label: auth.user?.username ?? 'Player',
                  ),
                  const SizedBox(width: 12),
                  _StatChip(
                    icon: '🎮',
                    label: '${auth.user?.gamesPlayed ?? 0} games',
                  ),
                  const SizedBox(width: 12),
                  _StatChip(
                    icon: '🏆',
                    label: '${auth.user?.gamesWon ?? 0} wins',
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text(
                'Available Tables',
                style: GoogleFonts.playfairDisplay(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            Expanded(
              child: game.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppTheme.primaryGreen),
                    )
                  : game.tables.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('🃏', style: TextStyle(fontSize: 48)),
                              const SizedBox(height: 12),
                              Text(
                                'No tables available',
                                style: GoogleFonts.lato(color: Colors.white54),
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                onPressed: () => game.fetchTables(),
                                child: const Text('Refresh'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: game.tables.length,
                          itemBuilder: (ctx, i) => TableCard(
                            table: game.tables[i],
                            onJoin: () => _onJoinTable(game.tables[i]),
                          ),
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const WalletScreen()),
        ),
        backgroundColor: AppTheme.gold,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('Buy Chips'),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String icon;
  final String label;
  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(label,
              style: GoogleFonts.lato(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}
