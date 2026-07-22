import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import 'package:coinquest_app/core/constants/app_colors.dart';
import 'package:coinquest_app/core/routing/app_router.dart';
import 'package:coinquest_app/shared_widgets/bottom_nav_dock.dart';

class CategoryItem {
  final String title;
  final double amount;
  final double percent;
  final IconData icon;
  final Color color;

  const CategoryItem({
    required this.title,
    required this.amount,
    required this.percent,
    required this.icon,
    required this.color,
  });
}

class TransactionItem {
  final String title;
  final String subtitle;
  final double amount;
  final IconData icon;
  final Color color;

  const TransactionItem({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.icon,
    required this.color,
  });
}

class SpendingAnalyticsScreen extends StatefulWidget {
  const SpendingAnalyticsScreen({super.key});

  @override
  State<SpendingAnalyticsScreen> createState() =>
      _SpendingAnalyticsScreenState();
}

class _SpendingAnalyticsScreenState extends State<SpendingAnalyticsScreen> {
  int _navIndex = 0;

  // TODO: replace with real data from analytics API
  final double _weeklyTotal = 3420.50;
  final double _weeklyChangePercent = 12.0;

  final List<CategoryItem> _categories = const [
    CategoryItem(
      title: 'Transport',
      amount: 840.00,
      percent: 0.65,
      icon: Icons.directions_car_rounded,
      color: Color(0xFFEAB308), // yellow
    ),
    CategoryItem(
      title: 'Shopping',
      amount: 1250.20,
      percent: 0.85,
      icon: Icons.shopping_bag_rounded,
      color: Color(0xFFA78BFA), // purple
    ),
    CategoryItem(
      title: 'Entertainment',
      amount: 620.15,
      percent: 0.45,
      icon: Icons.movie_rounded,
      color: Color(0xFF34D399), // green
    ),
  ];

  final List<TransactionItem> _transactions = const [
    TransactionItem(
      title: 'Cyber Gear Pro',
      subtitle: 'ELECTRONICS · \$199.00',
      amount: -199.00,
      icon: Icons.headphones_rounded,
      color: AppColors.secondary,
    ),
    TransactionItem(
      title: 'Hyper Charge Station',
      subtitle: 'ELECTRONICS · \$199.00',
      amount: -45.50,
      icon: Icons.electric_bolt_rounded,
      color: Color(0xFFEAB308),
    ),
    TransactionItem(
      title: 'Holodeck Cinema',
      subtitle: 'ENTERTAINMENT · \$32.00',
      amount: -32.00,
      icon: Icons.videocam_rounded,
      color: Color(0xFF34D399),
    ),
  ];

  void _onNavTap(int index) {
    setState(() => _navIndex = index);
    if (index == 0) context.go(AppRoutes.proHome);
    if (index == 1) context.go(AppRoutes.learnPro);
    if (index == 2)
      context.go(AppRoutes.community); // ← BUG! Should be analytics
    if (index == 3) context.go(AppRoutes.profile);
    // Community (2), Profile (3) — pending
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
                    _buildTitleBlock(),
                    const SizedBox(height: 20),
                    _buildWeeklyTrendCard(),
                    const SizedBox(height: 28),
                    _buildSectionHeader(
                      'Top Categories',
                      trailing: _buildFilterChip(),
                    ),
                    const SizedBox(height: 14),
                    ..._categories.map(
                      (c) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildCategoryCard(c),
                      ),
                    ),
                    const SizedBox(height: 28),
                    _buildSectionHeader(
                      'Recent Transactions',
                      trailing: _buildTodayChip(),
                    ),
                    const SizedBox(height: 14),
                    ..._transactions.map(
                      (t) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildTransactionTile(t),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildSeeAllLink(),
                    const SizedBox(height: 20),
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
      children: [
        GestureDetector(
          onTap: () => context.go(AppRoutes.proHome),
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.onSurface,
            size: 18,
          ),
        ),
        const SizedBox(width: 14),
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
        const Spacer(),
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
      ],
    );
  }

  Widget _buildTitleBlock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Spending Analytics',
          style: GoogleFonts.manrope(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Track your spending and level up your financial health.',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: AppColors.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyTrendCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer.withOpacity(0.6),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WEEKLY TREND',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurfaceVariant,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${_weeklyTotal.toStringAsFixed(2)}',
                style: GoogleFonts.manrope(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.tertiary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '+${_weeklyChangePercent.toStringAsFixed(0)}% vs LAST WEEK',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.tertiary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Sparkline placeholder — replace with real chart widget
          Container(
            height: 60,
            width: double.infinity,
            child: CustomPaint(painter: _SparklinePainter()),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                .map(
                  (day) => Text(
                    day,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, {required Widget trailing}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        trailing,
      ],
    );
  }

  Widget _buildFilterChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh.withOpacity(0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'This Week',
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 14,
            color: AppColors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }

  Widget _buildTodayChip() {
    return Text(
      'TODAY',
      style: GoogleFonts.jetBrainsMono(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurfaceVariant,
        letterSpacing: 1,
      ),
    );
  }

  Widget _buildCategoryCard(CategoryItem cat) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: cat.color.withOpacity(0.15),
                    ),
                    child: Icon(cat.icon, size: 16, color: cat.color),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    cat.title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface,
                    ),
                  ),
                ],
              ),
              Text(
                '\$${cat.amount.toStringAsFixed(2)}',
                style: GoogleFonts.manrope(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: cat.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: cat.percent,
              minHeight: 6,
              backgroundColor: AppColors.surfaceContainerHigh,
              valueColor: AlwaysStoppedAnimation(cat.color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionTile(TransactionItem t) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: t.color.withOpacity(0.15),
            ),
            child: Icon(t.icon, size: 18, color: t.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.title,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  t.subtitle,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 9,
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 0.5,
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

  Widget _buildSeeAllLink() {
    return GestureDetector(
      onTap: () {
        // TODO: navigate to full transactions list
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'SEE ALL TRANSACTIONS',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(width: 6),
          Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.primary),
        ],
      ),
    );
  }
}

// Simple sparkline painter — replace with fl_chart or syncfusion_flutter_charts for production
class _SparklinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary.withOpacity(0.6)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = AppColors.primary.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    final path = Path();
    final points = [
      Offset(size.width * 0.0, size.height * 0.7),
      Offset(size.width * 0.15, size.height * 0.5),
      Offset(size.width * 0.3, size.height * 0.6),
      Offset(size.width * 0.45, size.height * 0.3),
      Offset(size.width * 0.6, size.height * 0.4),
      Offset(size.width * 0.75, size.height * 0.2),
      Offset(size.width * 0.9, size.height * 0.35),
      Offset(size.width * 1.0, size.height * 0.15),
    ];

    path.moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    // Fill area under line
    final fillPath = Path.from(path);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();
    canvas.drawPath(fillPath, fillPaint);

    canvas.drawPath(path, paint);

    // Draw dots at peaks
    final dotPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;

    for (final point in points) {
      canvas.drawCircle(point, 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
