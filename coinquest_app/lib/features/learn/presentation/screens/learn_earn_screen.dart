import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import 'package:coinquest_app/core/constants/app_colors.dart';
import 'package:coinquest_app/core/routing/app_router.dart';
import 'package:coinquest_app/shared_widgets/bottom_nav_dock.dart';

enum Difficulty { beginner, intermediate, advanced }

class TopicItem {
  final String title;
  final Difficulty difficulty;
  final int xp;
  final IconData icon;
  final Color iconColor;
  final bool isCompleted;

  const TopicItem({
    required this.title,
    required this.difficulty,
    required this.xp,
    required this.icon,
    required this.iconColor,
    this.isCompleted = false,
  });
}

class FeaturedQuiz {
  final String title;
  final String description;
  final int xp;
  final String badge;
  final int questionCount;
  final bool inProgress;

  const FeaturedQuiz({
    required this.title,
    required this.description,
    required this.xp,
    required this.badge,
    required this.questionCount,
    this.inProgress = false,
  });
}

class LearnEarnScreen extends StatefulWidget {
  const LearnEarnScreen({super.key});

  @override
  State<LearnEarnScreen> createState() => _LearnEarnScreenState();
}

class _LearnEarnScreenState extends State<LearnEarnScreen> {
  int _navIndex = 1;

  // TODO: replace with real data from learning API
  final int _totalXp = 2450;

  final FeaturedQuiz _featured = const FeaturedQuiz(
    title: 'What is Compound\nInterest?',
    description:
        'Discover how money grows on itself — the 8th wonder of the world!',
    xp: 35,
    badge: 'Scholar Badge',
    questionCount: 5,
    inProgress: true,
  );

  final List<TopicItem> _topics = const [
    TopicItem(
      title: 'Compound Interest',
      difficulty: Difficulty.beginner,
      xp: 25,
      icon: Icons.trending_up_rounded,
      iconColor: Color(0xFF8B5CF6),
    ),
    TopicItem(
      title: 'Budgeting Basics',
      difficulty: Difficulty.beginner,
      xp: 25,
      icon: Icons.account_balance_wallet_rounded,
      iconColor: Color(0xFFF59E0B),
      isCompleted: true,
    ),
    TopicItem(
      title: 'Credit Cards 101',
      difficulty: Difficulty.intermediate,
      xp: 35,
      icon: Icons.credit_card_rounded,
      iconColor: Color(0xFF06B6D4),
    ),
    TopicItem(
      title: 'Emergency Fund',
      difficulty: Difficulty.beginner,
      xp: 20,
      icon: Icons.shield_rounded,
      iconColor: Color(0xFF10B981),
      isCompleted: true,
    ),
    TopicItem(
      title: 'Stock Market',
      difficulty: Difficulty.advanced,
      xp: 50,
      icon: Icons.show_chart_rounded,
      iconColor: Color(0xFFEC4899),
    ),
    TopicItem(
      title: 'Tax Basics',
      difficulty: Difficulty.intermediate,
      xp: 40,
      icon: Icons.receipt_long_rounded,
      iconColor: Color(0xFFF97316),
    ),
  ];

  void _onNavTap(int index) {
    setState(() => _navIndex = index);
    if (index == 0) context.go(AppRoutes.home);
    if (index == 1) context.go(AppRoutes.learn);
    if (index == 2) context.go(AppRoutes.community);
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
                    _buildTitleBlock(),
                    const SizedBox(height: 20),
                    _buildFeaturedQuizCard(),
                    const SizedBox(height: 28),
                    _buildTopicsHeader(),
                    const SizedBox(height: 14),
                    _buildTopicsGrid(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            BottomNavDock(
              currentIndex: _navIndex,
              onTap: _onNavTap,
              segment: UserSegment.junior, // 13-15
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
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primaryContainer.withOpacity(0.3),
          ),
          child: Icon(
            Icons.emoji_events_rounded,
            size: 16,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildTitleBlock() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'LEARN & EARN',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Your Quests',
                style: GoogleFonts.manrope(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'TOTAL XP',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurfaceVariant,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _totalXp.toString(),
              style: GoogleFonts.manrope(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFeaturedQuizCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.25),
            AppColors.surfaceContainer.withOpacity(0.6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.star_rounded, size: 14, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                'FEATURED QUIZ',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _featured.title,
            style: GoogleFonts.manrope(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.onSurface,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _featured.description,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildMetaChip('+${_featured.xp} XP', AppColors.primary),
              const SizedBox(width: 8),
              _buildMetaChip(
                _featured.badge,
                AppColors.secondary,
                icon: Icons.workspace_premium_rounded,
              ),
              const SizedBox(width: 8),
              _buildMetaChip(
                '${_featured.questionCount} questions',
                AppColors.onSurfaceVariant,
                icon: Icons.help_outline_rounded,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: Icon(
                _featured.inProgress
                    ? Icons.play_circle_fill_rounded
                    : Icons.play_arrow_rounded,
                size: 18,
                color: AppColors.onPrimaryContainer,
              ),
              label: Text(
                _featured.inProgress ? 'QUIZ IN PROGRESS' : 'START QUIZ',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onPrimaryContainer,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryContainer,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(64),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaChip(String label, Color color, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicsHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'All Topics',
          style: GoogleFonts.manrope(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        GestureDetector(
          onTap: () {},
          child: Text(
            'See All',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopicsGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.95,
      ),
      itemCount: _topics.length,
      itemBuilder: (context, index) => _buildTopicCard(_topics[index]),
    );
  }

  Widget _buildTopicCard(TopicItem topic) {
    final String difficultyLabel = switch (topic.difficulty) {
      Difficulty.beginner => 'BEGINNER',
      Difficulty.intermediate => 'INTERMEDIATE',
      Difficulty.advanced => 'ADVANCED',
    };

    final Color difficultyColor = switch (topic.difficulty) {
      Difficulty.beginner => AppColors.tertiary,
      Difficulty.intermediate => Color(0xFFF59E0B),
      Difficulty.advanced => AppColors.error,
    };

    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer.withOpacity(0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: topic.isCompleted
                ? AppColors.tertiary.withOpacity(0.3)
                : AppColors.outlineVariant.withOpacity(0.15),
            width: topic.isCompleted ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: topic.iconColor.withOpacity(0.15),
                  ),
                  child: Icon(topic.icon, size: 18, color: topic.iconColor),
                ),
                if (topic.isCompleted)
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.tertiary.withOpacity(0.2),
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 12,
                      color: AppColors.tertiary,
                    ),
                  ),
              ],
            ),
            const Spacer(),
            Text(
              topic.title,
              style: GoogleFonts.manrope(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: difficultyColor,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  difficultyLabel,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    color: difficultyColor,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '+${topic.xp} XP',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
