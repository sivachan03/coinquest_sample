import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import 'package:coinquest_app/core/constants/app_colors.dart';
import 'package:coinquest_app/core/routing/app_router.dart';
import 'package:coinquest_app/shared_widgets/bottom_nav_dock.dart';

enum NudgeType { alert, protected, warning }

class NudgeItem {
  final String title;
  final String description;
  final String timeAgo;
  final NudgeType type;

  const NudgeItem({
    required this.title,
    required this.description,
    required this.timeAgo,
    required this.type,
  });
}

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  int _navIndex = 0;

  // TODO: replace with real data from insights/AI API
  final String _mainInsight =
      "You are spending 15% more on food this week. Try cooking at home to hit your Laptop savings goal.";

  final List<NudgeItem> _nudges = const [
    NudgeItem(
      title: 'Subscription Alert',
      description: 'Netflix price increased by \$2.00. Still using it daily?',
      timeAgo: 'PAST 7 DAYS',
      type: NudgeType.alert,
    ),
    NudgeItem(
      title: 'Streak Protected',
      description:
          'Auto-transfer of \$10.00 kept your "Wealth Builder" streak alive!',
      timeAgo: 'PAST 7 DAYS',
      type: NudgeType.protected,
    ),
    NudgeItem(
      title: 'Impulse Check',
      description: "You've visited Amazon 3 times. Need a 24h cooldown?",
      timeAgo: 'PAST 7 DAYS',
      type: NudgeType.warning,
    ),
  ];

  void _onNavTap(int index) {
    setState(() => _navIndex = index);
    if (index == 0) context.go(AppRoutes.proHome);
    if (index == 1) context.go(AppRoutes.learn);
    if (index == 2) context.go(AppRoutes.community);
    if (index == 3) context.go(AppRoutes.profile);
    // Community (2), Profile (3) — pending
  }

  void _onViewBudgetTips() {
    // TODO: navigate to full budget-tips screen once built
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
                    const SizedBox(height: 20),
                    _buildInsightCard(),
                    const SizedBox(height: 28),
                    Text(
                      'Recent Nudges',
                      style: GoogleFonts.manrope(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'PAST 7 DAYS',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurfaceVariant,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ..._nudges.map(
                      (n) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildNudgeTile(n),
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

  Widget _buildInsightCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer.withOpacity(0.6),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.15),
            blurRadius: 24,
            spreadRadius: 2,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Placeholder banner — swap with real illustration asset later
          Container(
            height: 130,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryContainer.withOpacity(0.5),
                  AppColors.surfaceContainerHighest,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 40,
                color: AppColors.primary.withOpacity(0.8),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildInsightText(),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _onViewBudgetTips,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryContainer,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(64),
                      ),
                    ),
                    child: Text(
                      'View Budget Tips',
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightText() {
    // Splits the "15%" and "Laptop" into bold spans, rest as regular text —
    // matches the screenshot's mixed-emphasis body copy.
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: GoogleFonts.inter(
          fontSize: 14,
          color: AppColors.onSurfaceVariant,
          height: 1.5,
        ),
        children: [
          const TextSpan(text: 'You are spending '),
          TextSpan(
            text: '15% more',
            style: TextStyle(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const TextSpan(
            text: ' on food this week. Try cooking at home to hit your ',
          ),
          TextSpan(
            text: 'Laptop',
            style: TextStyle(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const TextSpan(text: ' savings goal.'),
        ],
      ),
    );
  }

  Widget _buildNudgeTile(NudgeItem nudge) {
    final (icon, color) = switch (nudge.type) {
      NudgeType.alert => (
        Icons.notifications_active_rounded,
        AppColors.secondary,
      ),
      NudgeType.protected => (Icons.shield_rounded, AppColors.tertiary),
      NudgeType.warning => (Icons.warning_rounded, AppColors.error),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer.withOpacity(0.5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.15),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nudge.title,
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  nudge.description,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
