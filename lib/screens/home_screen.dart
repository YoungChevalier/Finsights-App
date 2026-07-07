import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/mock_data.dart';
import '../services/streak_service.dart';
import '../theme/app_theme.dart';
import '../widgets/profile_header.dart';
import '../widgets/streak_tracker.dart';
import '../widgets/lesson_cards.dart';
import '../widgets/friends_feed.dart';

/// The main home screen that orchestrates all gamification sections.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final StreakService _streakService = StreakService();
  bool _isLoading = true;

  // Section entrance animations
  late final AnimationController _entranceController;
  late final List<Animation<double>> _sectionFades;
  late final List<Animation<Offset>> _sectionSlides;

  @override
  void initState() {
    super.initState();
    _initStreak();
    _setupEntranceAnimations();
  }

  void _setupEntranceAnimations() {
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Create staggered fade + slide for 5 sections
    _sectionFades = List.generate(5, (i) {
      final start = i * 0.12;
      final end = start + 0.35;
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _entranceController,
          curve: Interval(start, end.clamp(0.0, 1.0), curve: Curves.easeOut),
        ),
      );
    });

    _sectionSlides = List.generate(5, (i) {
      final start = i * 0.12;
      final end = start + 0.35;
      return Tween<Offset>(
        begin: const Offset(0, 0.15),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _entranceController,
          curve: Interval(start, end.clamp(0.0, 1.0), curve: Curves.easeOutCubic),
        ),
      );
    });
  }

  Future<void> _initStreak() async {
    await _streakService.initializeStreak();
    if (mounted) {
      setState(() => _isLoading = false);
      _entranceController.forward();
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.surfaceGradient,
        ),
        child: SafeArea(
          child: _isLoading ? _buildLoadingState() : _buildContent(),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
        strokeWidth: 2.5,
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppTheme.spacingSm),

          // Top bar
          _buildTopBar(),
          const SizedBox(height: AppTheme.spacingLg),

          // Section 0: Profile Header
          _animatedSection(
            index: 0,
            child: ProfileHeader(user: MockData.currentUser),
          ),
          const SizedBox(height: AppTheme.spacingLg),

          // Section 1: Streak Tracker
          _animatedSection(
            index: 1,
            child: StreakTracker(
              streakCount: _streakService.currentStreak,
              weekProgress: _streakService.weekProgress,
              todayWeekdayIndex: _streakService.todayWeekdayIndex,
            ),
          ),
          const SizedBox(height: AppTheme.spacingLg),

          // Section 2: City promo card
          _animatedSection(
            index: 2,
            child: _buildCityPromo(),
          ),
          const SizedBox(height: AppTheme.spacingLg),

          // Section 3: Quick Learn Cards
          _animatedSection(
            index: 3,
            child: const LessonCards(lessons: MockData.lessons),
          ),
          const SizedBox(height: AppTheme.spacingLg),

          // Section 4: Friends Activity Feed
          _animatedSection(
            index: 4,
            child: const FriendsFeed(activities: MockData.friendActivities),
          ),
          const SizedBox(height: AppTheme.spacingXl),
        ],
      ),
    );
  }

  Widget _animatedSection({required int index, required Widget child}) {
    return FadeTransition(
      opacity: _sectionFades[index],
      child: SlideTransition(
        position: _sectionSlides[index],
        child: child,
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FinSights',
              style: GoogleFonts.outfit(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                foreground: Paint()
                  ..shader = AppTheme.primaryGradient.createShader(
                    const Rect.fromLTWH(0, 0, 200, 40),
                  ),
              ),
            ),
            Text(
              _getGreeting(),
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppTheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        // Notification bell
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.surfaceVariant.withOpacity(0.7),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withOpacity(0.08),
            ),
          ),
          child: Stack(
            children: [
              const Icon(
                Icons.notifications_outlined,
                color: AppTheme.onSurface,
                size: 22,
              ),
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.error,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariant.withOpacity(0.95),
        border: Border(
          top: BorderSide(
            color: Colors.white.withOpacity(0.06),
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacingLg,
            vertical: AppTheme.spacingSm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(Icons.home_rounded, 'Home', true, null),
              _navItem(Icons.leaderboard_rounded, 'Ranks', false, '/leaderboard'),
              _navItem(Icons.location_city_rounded, 'City', false, '/city'),
              _navItem(Icons.dynamic_feed_rounded, 'Feed', false, '/feed'),
              _navItem(Icons.person_outline_rounded, 'Profile', false, null),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, bool isActive, String? route) {
    return GestureDetector(
      onTap: route != null ? () => Navigator.pushNamed(context, route) : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 24,
            color: isActive ? AppTheme.primary : AppTheme.onSurfaceVariant,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive ? AppTheme.primary : AppTheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          if (isActive)
            Container(
              width: 16,
              height: 2.5,
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            )
          else
            const SizedBox(height: 2.5),
        ],
      ),
    );
  }

  Widget _buildCityPromo() {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/city'),
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0D0B2E), Color(0xFF1A1145)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(
            color: AppTheme.primary.withOpacity(0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // City emoji stack
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: const Center(
                child: Text('🏙️', style: TextStyle(fontSize: 28)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'My Future City',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Save money, unlock buildings!',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppTheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: AppTheme.primary.withOpacity(0.6),
            ),
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning ☀️';
    if (hour < 17) return 'Good afternoon 🌤️';
    return 'Good evening 🌙';
  }
}
