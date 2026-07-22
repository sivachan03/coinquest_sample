import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import 'package:coinquest_app/core/constants/app_colors.dart';
import 'package:coinquest_app/core/routing/app_router.dart';
import 'package:coinquest_app/shared_widgets/bottom_nav_dock.dart';
import '../widgets/donut_chart.dart';

class TransactionItem {
  final String title;
  final String category;
  final double amount;
  final String timeAgo;
  final IconData icon;
  final Color categoryColor;

  const TransactionItem({
    required this.title,
    required this.category,
    required this.amount,
    required this.timeAgo,
    required this.icon,
    required this.categoryColor,
  });
}

class ProDashboardScreen extends StatefulWidget {
  const ProDashboardScreen({super.key});

  @override
  State<ProDashboardScreen> createState() => _ProDashboardScreenState();
}

class _ProDashboardScreenState extends State<ProDashboardScreen> {
  int _navIndex = 0;

  // TODO: replace with real data from accounts/budgeting API
  final double _liquidity = 1240.50;
  final double _weeklyChangePercent = 4.2;
  final double _needsSpent = 500;
  final double _wantsSpent = 120;
  final double _savingsSaved = 200;

  final List<TransactionItem> _transactions = const [
    TransactionItem(
      title: 'Grocery Run',
      category: 'Needs',
      amount: -45.20,
      timeAgo: '3 hours ago',
      icon: Icons.shopping_basket_rounded,
      categoryColor: AppColors.primary,
    ),
    TransactionItem(
      title: 'Streaming Subs',
      category: 'Wants',
      amount: -14.99,
      timeAgo: 'Yesterday',
      icon: Icons.subscriptions_rounded,
      categoryColor: AppColors.secondary,
    ),
  ];

  void _onNavTap(int index) {
    setState(() => _navIndex = index);
    if (index == 0) context.go(AppRoutes.proHome);
    if (index == 1) context.go(AppRoutes.learnPro);
    if (index == 2) context.go(AppRoutes.analytics); // ← FIXED: was community
    if (index == 3) context.go(AppRoutes.profile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    _buildHeader(),
                    const SizedBox(height: 24),
                    _buildLiquidityBlock(),
                    const SizedBox(height: 24),
                    _buildBudgetCard(),
                    const SizedBox(height: 20),
                    _buildActionRow(),
                    const SizedBox(height: 28),
                    _buildQuestsHeader(),
                    const SizedBox(height: 12),
                    ..._transactions.map(
                      (t) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildTransactionTile(t),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            BottomNavDock(
              currentIndex: _navIndex,
              onTap: _onNavTap,
              segment: UserSegment.senior,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.primary, AppColors.primaryContainer],
                ),
              ),
              child: const Icon(
                Icons.savings_rounded,
                size: 16,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'CoinQuest',
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'LVL 12',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              Icons.notifications_none_rounded,
              color: AppColors.onSurfaceVariant,
              size: 22,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLiquidityBlock() {
    return Column(
      children: [
        Text(
          'CURRENT LIQUIDITY',
          style: GoogleFonts.jetBrainsMono(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurfaceVariant,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '\$${_liquidity.toStringAsFixed(2)}',
          style: GoogleFonts.manrope(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.trending_up_rounded,
              color: AppColors.tertiary,
              size: 14,
            ),
            const SizedBox(width: 4),
            Text(
              '+${_weeklyChangePercent.toStringAsFixed(1)}% this week',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.tertiary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBudgetCard() {
    final total = _needsSpent + _wantsSpent + _savingsSaved;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer.withOpacity(0.6),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          DonutChart(
            segments: [
              DonutSegment(value: _needsSpent, color: AppColors.primary),
              DonutSegment(value: _wantsSpent, color: AppColors.secondary),
              DonutSegment(value: _savingsSaved, color: AppColors.tertiary),
            ],
            centerChild: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'BUDGET RATIO',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${(_needsSpent / total * 100).round()}/${(_wantsSpent / total * 100).round()}/${(_savingsSaved / total * 100).round()}',
                  style: GoogleFonts.manrope(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildLegendRow(
            'Needs',
            'ESSENTIALS',
            _needsSpent,
            AppColors.primary,
          ),
          const SizedBox(height: 12),
          _buildLegendRow(
            'Wants',
            'LIFESTYLE',
            _wantsSpent,
            AppColors.secondary,
          ),
          const SizedBox(height: 12),
          _buildLegendRow(
            'Savings',
            'FUTURE',
            _savingsSaved,
            AppColors.tertiary,
            isSaved: true,
          ),
        ],
      ),
    );
  }

  Widget _buildLegendRow(
    String label,
    String sublabel,
    double amount,
    Color color, {
    bool isSaved = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                Text(
                  sublabel,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 9,
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ],
        ),
        Text(
          '\$${amount.toStringAsFixed(0)} ${isSaved ? "saved" : "spent"}',
          style: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildActionRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildActionButton(Icons.add_rounded, 'Deposit', onTap: () {}),
        _buildActionButton(Icons.swap_horiz_rounded, 'Transfer', onTap: () {}),
        _buildActionButton(
          Icons.analytics_outlined,
          'Analytics',
          onTap: () => context.go(AppRoutes.analytics),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    IconData icon,
    String label, {
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,

      // TODO: wire deposit/transfer/analytics flows once built
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceContainerHigh.withOpacity(0.6),
            ),
            child: Icon(icon, color: AppColors.onSurface, size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestsHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Active Quests',
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        GestureDetector(
          onTap: () {
            // TODO: navigate to full transactions/quests list
          },
          child: Text(
            'VIEW ALL',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
              letterSpacing: 1,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionTile(TransactionItem t) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer.withOpacity(0.5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: t.categoryColor.withOpacity(0.15),
            ),
            child: Icon(t.icon, size: 18, color: t.categoryColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                Text(
                  'Assigned to: ${t.category} · ${t.timeAgo}',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '-\$${t.amount.abs().toStringAsFixed(2)}',
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.error,
            ),
          ),
        ],
      ),
    );
  }
}
