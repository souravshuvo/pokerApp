import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../providers/wallet_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/game_models.dart';
import '../../utils/app_theme.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WalletProvider>().fetchBalance();
      context.read<WalletProvider>().fetchPackages();
      context.read<WalletProvider>().fetchTransactions();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      appBar: AppBar(
        backgroundColor: AppTheme.cardBg,
        title: Text('Wallet',
            style: GoogleFonts.playfairDisplay(
                color: AppTheme.gold, fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryGreen,
          tabs: const [
            Tab(text: 'Buy Chips'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Balance header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1B4332), Color(0xFF0A1A0D)],
              ),
            ),
            child: Column(
              children: [
                const Text('🪙', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 8),
                Text(
                  '${auth.user?.chips ?? wallet.chips}',
                  style: GoogleFonts.playfairDisplay(
                    color: AppTheme.gold,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Total Chips',
                  style: GoogleFonts.lato(color: Colors.white54),
                ),
              ],
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _BuyChipsTab(wallet: wallet, auth: auth),
                _HistoryTab(wallet: wallet),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BuyChipsTab extends StatefulWidget {
  final WalletProvider wallet;
  final AuthProvider auth;

  const _BuyChipsTab({required this.wallet, required this.auth});

  @override
  State<_BuyChipsTab> createState() => _BuyChipsTabState();
}

class _BuyChipsTabState extends State<_BuyChipsTab> {
  String _selectedPayment = 'card';

  final List<Map<String, dynamic>> _packages = [
    {'id': 'starter', 'chips': 1000, 'price': 0.99, 'label': 'Starter', 'emoji': '💰', 'bonus': ''},
    {'id': 'popular', 'chips': 5000, 'price': 3.99, 'label': 'Popular', 'emoji': '💎', 'bonus': '+500 bonus'},
    {'id': 'pro', 'chips': 15000, 'price': 9.99, 'label': 'Pro', 'emoji': '👑', 'bonus': '+2000 bonus'},
    {'id': 'whale', 'chips': 50000, 'price': 24.99, 'label': 'Whale', 'emoji': '🐋', 'bonus': '+10000 bonus'},
  ];

  void _buyChips(Map<String, dynamic> pkg) async {
    final result = await widget.wallet.buyChips(pkg['id'], _selectedPayment);

    if (mounted) {
      if (result) {
        widget.auth.updateChips(widget.wallet.chips);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.wallet.successMessage ?? 'Chips added!'),
            backgroundColor: AppTheme.primaryGreen,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.wallet.errorMessage ?? 'Purchase failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Select Package',
            style: GoogleFonts.playfairDisplay(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.9,
          ),
          itemCount: _packages.length,
          itemBuilder: (ctx, i) {
            final pkg = _packages[i];
            final isPopular = pkg['id'] == 'popular';
            return GestureDetector(
              onTap: () => _buyChips(pkg),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isPopular
                        ? [const Color(0xFF1A6B3C), const Color(0xFF0D3B20)]
                        : [AppTheme.cardBg, const Color(0xFF1A1E2E)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isPopular ? AppTheme.primaryGreen : Colors.white12,
                    width: isPopular ? 2 : 1,
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isPopular)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGreen,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text('BEST VALUE',
                            style: GoogleFonts.lato(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold)),
                      ),
                    Text(pkg['emoji'], style: const TextStyle(fontSize: 36)),
                    Text(pkg['label'],
                        style: GoogleFonts.playfairDisplay(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                    Text(
                      '${pkg['chips']} chips',
                      style: GoogleFonts.lato(
                          color: AppTheme.gold, fontWeight: FontWeight.bold),
                    ),
                    if ((pkg['bonus'] as String).isNotEmpty)
                      Text(pkg['bonus'],
                          style: GoogleFonts.lato(
                              color: AppTheme.primaryGreen, fontSize: 11)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '\$${pkg['price']}',
                        style: GoogleFonts.lato(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        Text('Payment Method',
            style: GoogleFonts.playfairDisplay(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...[
          {'id': 'card', 'label': 'Credit/Debit Card', 'icon': Icons.credit_card},
          {'id': 'paypal', 'label': 'PayPal', 'icon': Icons.payment},
          {'id': 'crypto', 'label': 'Cryptocurrency', 'icon': Icons.currency_bitcoin},
        ].map((pm) => _PaymentMethodTile(
              id: pm['id'] as String,
              label: pm['label'] as String,
              icon: pm['icon'] as IconData,
              selected: _selectedPayment == pm['id'],
              onTap: () => setState(() => _selectedPayment = pm['id'] as String),
            )),
      ],
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final String id, label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.id,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryGreen.withOpacity(0.15) : AppTheme.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppTheme.primaryGreen : Colors.white12,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? AppTheme.primaryGreen : Colors.white54),
            const SizedBox(width: 12),
            Text(label,
                style: GoogleFonts.lato(
                    color: selected ? Colors.white : Colors.white70)),
            const Spacer(),
            if (selected)
              const Icon(Icons.check_circle, color: AppTheme.primaryGreen, size: 20),
          ],
        ),
      ),
    );
  }
}

class _HistoryTab extends StatelessWidget {
  final WalletProvider wallet;
  const _HistoryTab({required this.wallet});

  @override
  Widget build(BuildContext context) {
    if (wallet.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen));
    }
    if (wallet.transactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📋', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('No transactions yet',
                style: GoogleFonts.lato(color: Colors.white54)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: wallet.transactions.length,
      itemBuilder: (ctx, i) {
        final t = wallet.transactions[i];
        final isPositive = t.type == 'purchase' || t.type == 'win';
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white10),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isPositive
                      ? AppTheme.primaryGreen.withOpacity(0.2)
                      : Colors.red.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPositive ? Icons.arrow_downward : Icons.arrow_upward,
                  color: isPositive ? AppTheme.primaryGreen : Colors.red,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.description,
                        style: GoogleFonts.lato(color: Colors.white, fontSize: 14)),
                    Text(
                      DateFormat('MMM d, yyyy hh:mm a').format(t.createdAt),
                      style: GoogleFonts.lato(color: Colors.white38, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Text(
                '${isPositive ? '+' : '-'}${t.amount}',
                style: GoogleFonts.lato(
                  color: isPositive ? AppTheme.primaryGreen : Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
