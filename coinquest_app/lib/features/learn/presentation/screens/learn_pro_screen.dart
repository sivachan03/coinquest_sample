import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import 'package:coinquest_app/core/constants/app_colors.dart';
import 'package:coinquest_app/core/routing/app_router.dart';
import 'package:coinquest_app/shared_widgets/bottom_nav_dock.dart';

enum ProCourseStatus { inProgress, nextUp, completed, locked, reference }

class ProCourseItem {
  final String title;
  final String description;
  final String duration;
  final ProCourseStatus status;
  final double? progress;
  final IconData icon;
  final String? certificate;

  const ProCourseItem({
    required this.title,
    required this.description,
    required this.duration,
    required this.status,
    required this.icon,
    this.progress,
    this.certificate,
  });
}

class LearnProScreen extends StatefulWidget {
  const LearnProScreen({super.key});

  @override
  State<LearnProScreen> createState() => _LearnProScreenState();
}

class _LearnProScreenState extends State<LearnProScreen> {
  int _navIndex = 1;

  final List<ProCourseItem> _courses = const [
    ProCourseItem(
      title: 'Credit Scores Explained',
      description: 'Understand how credit scores impact loan approvals, interest rates, and your financial future.',
      duration: '25 min',
      status: ProCourseStatus.inProgress,
      progress: 0.4,
      icon: Icons.credit_score_rounded,
    ),
    ProCourseItem(
      title: 'Budgeting 101',
      description: 'Build a realistic budget that accounts for part-time income, tuition, and living expenses.',
      duration: '20 min',
      status: ProCourseStatus.nextUp,
      icon: Icons.pie_chart_rounded,
    ),
    ProCourseItem(
      title: 'The Power of Interest',
      description: 'How compound interest works on student loans vs. savings — and why starting early matters.',
      duration: '30 min',
      status: ProCourseStatus.completed,
      icon: Icons.trending_up_rounded,
      certificate: 'Financial Literacy Certificate',
    ),
    ProCourseItem(
      title: 'Stock Simulator',
      description: 'Practice trading with virtual money. Learn risk management before investing real capital.',
      duration: '45 min',
      status: ProCourseStatus.locked,
      icon: Icons.show_chart_rounded,
    ),
    ProCourseItem(
      title: 'Financial Glossary',
      description: 'Quick reference for APR, amortization, escrow, and every term you need.',
      duration: '5 min',
      status: ProCourseStatus.reference,
      icon: Icons.menu_book_rounded,
    ),
  ];

  void _onNavTap(int index) {
  setState(() => _navIndex = index);
  if (index == 0) context.go(AppRoutes.proHome);      // HOME
  if (index == 1) context.go(AppRoutes.learnPro);    // BUDGET
  if (index == 2) context.go(AppRoutes.analytics);     // ANALYTICS ← FIXED
  if (index == 3) context.go(AppRoutes.profile);     // PROFILE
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
                    _buildTitleBlock(),
                    const SizedBox(height: 20),
                    _buildStatsRow(),
                    const SizedBox(height: 24),
                    ..._courses.map((c) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _buildCourseCard(c),
                    )),
                  ],
                ),
              ),
            ),
           BottomNavDock(
  currentIndex: _navIndex,
  onTap: _onNavTap,
  segment: UserSegment.senior,  // 16-18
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
                gradient: RadialGradient(colors: [AppColors.primary, AppColors.primaryContainer]),
              ),
              child: const Icon(Icons.savings_rounded, size: 16, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Text('CoinQuest',
                style: GoogleFonts.manrope(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primaryContainer.withOpacity(0.3),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text('PRO',
              style: GoogleFonts.jetBrainsMono(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
        ),
      ],
    );
  }

  Widget _buildTitleBlock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: GoogleFonts.manrope(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.onSurface),
            children: [
              const TextSpan(text: 'Financial '),
              TextSpan(text: 'Skills', style: TextStyle(color: AppColors.primary)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Build real-world financial knowledge with practical, career-ready modules.',
          style: GoogleFonts.inter(fontSize: 13, color: AppColors.onSurfaceVariant, height: 1.4),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(child: _buildStatBox(icon: Icons.school_rounded, value: '3', label: 'COMPLETED', color: AppColors.tertiary)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatBox(icon: Icons.hourglass_empty_rounded, value: '2', label: 'IN PROGRESS', color: AppColors.primary)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatBox(icon: Icons.workspace_premium_rounded, value: '1', label: 'CERTIFICATES', color: Colors.amber)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatBox(icon: Icons.timer_rounded, value: '120m', label: 'TIME SPENT', color: AppColors.secondary)),
      ],
    );
  }

  Widget _buildStatBox({required IconData icon, required String value, required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer.withOpacity(0.6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 6),
          Text(value, style: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.onSurface)),
          const SizedBox(height: 2),
          Text(label,
              textAlign: TextAlign.center,
              style: GoogleFonts.jetBrainsMono(fontSize: 8, fontWeight: FontWeight.w600, color: AppColors.onSurfaceVariant, letterSpacing: 0.3)),
        ],
      ),
    );
  }

  Widget _buildCourseCard(ProCourseItem course) {
    final bool isLocked = course.status == ProCourseStatus.locked;
    final Color accent = switch (course.status) {
      ProCourseStatus.completed => AppColors.tertiary,
      ProCourseStatus.nextUp => AppColors.secondary,
      ProCourseStatus.locked => AppColors.outline,
      _ => AppColors.primary,
    };

    return Opacity(
      opacity: isLocked ? 0.5 : 1.0,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer.withOpacity(0.6),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: course.status == ProCourseStatus.completed
                ? AppColors.tertiary.withOpacity(0.4)
                : AppColors.outlineVariant.withOpacity(0.2),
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
                  decoration: BoxDecoration(shape: BoxShape.circle, color: accent.withOpacity(0.15)),
                  child: Icon(isLocked ? Icons.lock_rounded : course.icon, size: 18, color: accent),
                ),
                if (course.status == ProCourseStatus.completed && course.certificate != null)
                  _buildBadge('CERTIFIED', AppColors.tertiary),
                if (course.status == ProCourseStatus.locked)
                  _buildBadge('LOCKED', AppColors.outline),
                if (course.status == ProCourseStatus.inProgress || course.status == ProCourseStatus.nextUp)
                  _buildBadge(course.duration, AppColors.onSurfaceVariant),
              ],
            ),
            const SizedBox(height: 14),
            Text(course.title,
                style: GoogleFonts.manrope(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.onSurface)),
            const SizedBox(height: 6),
            Text(course.description,
                style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.onSurfaceVariant, height: 1.4)),
            if (course.status == ProCourseStatus.inProgress) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: course.progress,
                  minHeight: 8,
                  backgroundColor: AppColors.surfaceContainerHigh,
                  valueColor: AlwaysStoppedAnimation(accent),
                ),
              ),
            ],
            const SizedBox(height: 16),
            _buildCourseButton(course, accent),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(999)),
      child: Text(text, style: GoogleFonts.jetBrainsMono(fontSize: 9, fontWeight: FontWeight.w700, color: color, letterSpacing: 0.5)),
    );
  }

  Widget _buildCourseButton(ProCourseItem course, Color accent) {
    final String label = switch (course.status) {
      ProCourseStatus.inProgress => 'Resume',
      ProCourseStatus.nextUp => 'Start Module',
      ProCourseStatus.completed => 'Review',
      ProCourseStatus.locked => 'Complete Prior Modules',
      ProCourseStatus.reference => 'Open Reference',
    };
    final bool disabled = course.status == ProCourseStatus.locked;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: disabled ? null : () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: disabled ? AppColors.surfaceContainerHigh : accent,
          disabledBackgroundColor: AppColors.surfaceContainerHigh,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(64)),
        ),
        child: Text(label,
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: disabled ? AppColors.onSurfaceVariant.withOpacity(0.5) : AppColors.background,
            )),
      ),
    );
  }
}