import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/leaderboard_entry.dart';
import '../services/leaderboard_provider.dart';
import '../services/mock_leaderboard_provider.dart';
import '../theme/app_theme.dart';

/// Leaderboard screen with "My College" / "All Colleges" tab switching.
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  final LeaderboardProvider _provider = MockLeaderboardProvider();

  late final TabController _tabController;
  List<LeaderboardEntry> _collegeEntries = [];
  List<LeaderboardEntry> _allEntries = [];
  bool _isLoading = true;
  int _activeTab = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _activeTab = _tabController.index);
      }
    });
    _loadData();
  }

  Future<void> _loadData() async {
    final college = await _provider.getCollegeLeaderboard('IIT Delhi');
    final all = await _provider.getAllCollegesLeaderboard();
    if (mounted) {
      setState(() {
        _collegeEntries = college;
        _allEntries = all;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<LeaderboardEntry> get _currentEntries =>
      _activeTab == 0 ? _collegeEntries : _allEntries;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.surfaceGradient),
        child: SafeArea(
          child: _isLoading ? _buildLoading() : _buildContent(),
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
        strokeWidth: 2.5,
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        const SizedBox(height: AppTheme.spacingSm),
        _buildTopBar(),
        const SizedBox(height: AppTheme.spacingMd),
        _buildTabBar(),
        const SizedBox(height: AppTheme.spacingMd),
        // Podium for top 3
        if (_currentEntries.length >= 3)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
            child: _buildPodium(),
          ),
        const SizedBox(height: AppTheme.spacingMd),
        // Remaining entries
        Expanded(child: _buildRankedList()),
      ],
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.surfaceVariant.withOpacity(0.7),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppTheme.onSurface,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Leaderboard',
              style: GoogleFonts.outfit(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                foreground: Paint()
                  ..shader = AppTheme.primaryGradient.createShader(
                    const Rect.fromLTWH(0, 0, 200, 40),
                  ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.tertiary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(AppTheme.radiusXl),
              border: Border.all(color: AppTheme.tertiary.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.emoji_events_rounded,
                    size: 14, color: AppTheme.tertiary),
                const SizedBox(width: 4),
                Text(
                  'Week 23',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.tertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: AppTheme.surfaceVariant.withOpacity(0.5),
          borderRadius: BorderRadius.circular(AppTheme.radiusSm + 4),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorPadding: const EdgeInsets.all(3),
          dividerColor: Colors.transparent,
          labelColor: AppTheme.surface,
          unselectedLabelColor: AppTheme.onSurfaceVariant,
          labelStyle: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          tabs: const [
            Tab(text: 'My College'),
            Tab(text: 'All Colleges'),
          ],
        ),
      ),
    );
  }

  Widget _buildPodium() {
    final top3 = _currentEntries.take(3).toList();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // 2nd place
        if (top3.length > 1) _buildPodiumSlot(top3[1], 2, 90),
        const SizedBox(width: 8),
        // 1st place
        _buildPodiumSlot(top3[0], 1, 115),
        const SizedBox(width: 8),
        // 3rd place
        if (top3.length > 2) _buildPodiumSlot(top3[2], 3, 75),
      ],
    );
  }

  Widget _buildPodiumSlot(LeaderboardEntry entry, int rank, double height) {
    final Color crownColor;
    final String medal;
    switch (rank) {
      case 1:
        crownColor = const Color(0xFFFFD700);
        medal = '🥇';
        break;
      case 2:
        crownColor = const Color(0xFFC0C0C0);
        medal = '🥈';
        break;
      default:
        crownColor = const Color(0xFFCD7F32);
        medal = '🥉';
    }

    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Medal
          Text(medal, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          // Avatar
          Container(
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: crownColor, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: crownColor.withOpacity(0.3),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: CircleAvatar(
              radius: rank == 1 ? 28 : 22,
              backgroundColor: entry.avatarColor.withOpacity(0.2),
              child: Text(
                entry.avatarLetter,
                style: GoogleFonts.outfit(
                  fontSize: rank == 1 ? 22 : 17,
                  fontWeight: FontWeight.w700,
                  color: entry.avatarColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Name
          Text(
            entry.username,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: entry.isCurrentUser ? AppTheme.primary : AppTheme.onSurface,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          // Savings
          Text(
            '₹${entry.weeklySavings}',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: crownColor,
            ),
          ),
          const SizedBox(height: 6),
          // Podium block
          Container(
            height: height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  crownColor.withOpacity(0.3),
                  crownColor.withOpacity(0.08),
                ],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              border: Border.all(
                color: crownColor.withOpacity(0.2),
              ),
            ),
            child: Center(
              child: Text(
                '#$rank',
                style: GoogleFonts.outfit(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: crownColor.withOpacity(0.4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRankedList() {
    final entries = _currentEntries.length > 3
        ? _currentEntries.sublist(3)
        : <LeaderboardEntry>[];

    if (entries.isEmpty) {
      return Center(
        child: Text(
          'Top 3 shown above',
          style: GoogleFonts.inter(
            color: AppTheme.onSurfaceVariant,
            fontSize: 13,
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        return _LeaderboardTile(
          entry: entries[index],
          index: index,
        );
      },
    );
  }
}

/// A single ranked row in the leaderboard list.
class _LeaderboardTile extends StatefulWidget {
  final LeaderboardEntry entry;
  final int index;

  const _LeaderboardTile({required this.entry, required this.index});

  @override
  State<_LeaderboardTile> createState() => _LeaderboardTileState();
}

class _LeaderboardTileState extends State<_LeaderboardTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slideController;
  late final Animation<Offset> _slideAnim;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0.2, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOut),
    );
    Future.delayed(Duration(milliseconds: 80 * widget.index), () {
      if (mounted) _slideController.forward();
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    return SlideTransition(
      position: _slideAnim,
      child: FadeTransition(
        opacity: _fadeAnim,
        child: Container(
          margin: const EdgeInsets.only(bottom: AppTheme.spacingSm),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: e.isCurrentUser
                ? AppTheme.primary.withOpacity(0.08)
                : AppTheme.surfaceVariant.withOpacity(0.5),
            borderRadius: BorderRadius.circular(AppTheme.radiusSm + 4),
            border: Border.all(
              color: e.isCurrentUser
                  ? AppTheme.primary.withOpacity(0.25)
                  : Colors.white.withOpacity(0.05),
            ),
          ),
          child: Row(
            children: [
              // Rank number
              SizedBox(
                width: 28,
                child: Text(
                  '#${e.rank}',
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: e.isCurrentUser
                        ? AppTheme.primary
                        : AppTheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Avatar
              CircleAvatar(
                radius: 18,
                backgroundColor: e.avatarColor.withOpacity(0.2),
                child: Text(
                  e.avatarLetter,
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: e.avatarColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Name + college
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.isCurrentUser ? '${e.username} (You)' : e.username,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: e.isCurrentUser
                            ? AppTheme.primary
                            : AppTheme.onSurface,
                      ),
                    ),
                    Text(
                      e.collegeName,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: AppTheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              // Streak badge
              if (e.streakDays >= 7)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: AppTheme.streakOrange.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                    border: Border.all(
                      color: AppTheme.streakOrange.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🔥', style: TextStyle(fontSize: 10)),
                      const SizedBox(width: 2),
                      Text(
                        '${e.streakDays}d',
                        style: GoogleFonts.inter(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.streakOrange,
                        ),
                      ),
                    ],
                  ),
                ),
              // Savings amount
              Text(
                '₹${e.weeklySavings}',
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.secondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
