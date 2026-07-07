import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/city_milestone.dart';
import '../models/smart_lock.dart';
import '../services/savings_provider.dart';
import '../services/mock_savings_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/city/isometric_city.dart';
import '../widgets/city/building_unlock_overlay.dart';
import '../widgets/city/smart_lock_panel.dart';

/// The "My Future City" screen — a visual goal-based savings tracker.
class CityScreen extends StatefulWidget {
  const CityScreen({super.key});

  @override
  State<CityScreen> createState() => _CityScreenState();
}

class _CityScreenState extends State<CityScreen> with TickerProviderStateMixin {
  // Swap this for a real provider in production
  final SavingsProvider _provider = MockSavingsProvider();

  int _balance = 0;
  List<SmartLock> _locks = [];
  bool _isLoading = true;
  int? _justUnlockedIndex;
  CityMilestone? _showingUnlockOverlay;

  // Add funds button animation
  late final AnimationController _fabPulse;
  late final Animation<double> _fabScale;

  // Balance counter animation
  late final AnimationController _balanceAnimController;
  int _displayBalance = 0;

  @override
  void initState() {
    super.initState();
    _fabPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _fabScale = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _fabPulse, curve: Curves.easeInOut),
    );

    _balanceAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _loadData();
  }

  Future<void> _loadData() async {
    final balance = await _provider.getBalance();
    final locks = await _provider.getSmartLocks();
    if (mounted) {
      setState(() {
        _balance = balance;
        _displayBalance = balance;
        _locks = locks;
        _isLoading = false;
      });
    }
  }

  Future<void> _addFunds() async {
    final oldBalance = _balance;
    final newBalance = await _provider.addFunds(100);

    // Check if a new milestone was crossed
    CityMilestone? newlyUnlocked;
    for (final m in CityMilestone.all) {
      if (!m.isUnlocked(oldBalance) && m.isUnlocked(newBalance)) {
        newlyUnlocked = m;
        break;
      }
    }

    // Animate balance counter
    final startBalance = _displayBalance;
    _balanceAnimController.reset();
    _balanceAnimController.addListener(() {
      if (mounted) {
        setState(() {
          _displayBalance = (startBalance +
                  (_balanceAnimController.value * (newBalance - startBalance)))
              .round();
        });
      }
    });
    _balanceAnimController.forward();

    setState(() {
      _balance = newBalance;
      if (newlyUnlocked != null) {
        _justUnlockedIndex = newlyUnlocked.index;
        _showingUnlockOverlay = newlyUnlocked;
      }
    });
  }

  Future<void> _createSmartLock() async {
    try {
      await _provider.createSmartLock(500, 30);
      await _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '🔒 ₹500 locked for 30 days! Earn a badge on maturity.',
              style: GoogleFonts.inter(fontWeight: FontWeight.w500),
            ),
            backgroundColor: const Color(0xFF7C4DFF),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$e'),
            backgroundColor: AppTheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _dismissUnlockOverlay() {
    setState(() {
      _showingUnlockOverlay = null;
      // Keep _justUnlockedIndex so the building stays animated
    });
  }

  @override
  void dispose() {
    _fabPulse.dispose();
    _balanceAnimController.dispose();
    super.dispose();
  }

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
    return Stack(
      children: [
        SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppTheme.spacingSm),
              _buildTopBar(),
              const SizedBox(height: AppTheme.spacingMd),
              _buildBalanceCard(),
              const SizedBox(height: AppTheme.spacingMd),

              // City visualization
              IsometricCity(
                balance: _balance,
                justUnlockedIndex: _justUnlockedIndex,
              ),
              const SizedBox(height: AppTheme.spacingMd),

              // Milestone progress
              _buildMilestoneProgress(),
              const SizedBox(height: AppTheme.spacingMd),

              // Add funds button
              _buildAddFundsButton(),
              const SizedBox(height: AppTheme.spacingLg),

              // Smart Lock panel
              SmartLockPanel(
                locks: _locks,
                availableBalance: _balance,
                onCreateLock: _createSmartLock,
              ),
              const SizedBox(height: AppTheme.spacingXl + 20),
            ],
          ),
        ),

        // Unlock celebration overlay
        if (_showingUnlockOverlay != null)
          BuildingUnlockOverlay(
            milestone: _showingUnlockOverlay!,
            onDismiss: _dismissUnlockOverlay,
          ),
      ],
    );
  }

  Widget _buildTopBar() {
    return Row(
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
            'My Future City',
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
        // City level
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          ),
          child: Text(
            '${CityMilestone.all.where((m) => m.isUnlocked(_balance)).length}/5',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppTheme.surface,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: AppTheme.glowCard(glowColor: AppTheme.secondary),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.secondary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: const Icon(
              Icons.account_balance_wallet_rounded,
              color: AppTheme.secondary,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Savings Balance',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppTheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '₹${_formatAmount(_displayBalance)}',
                  style: GoogleFonts.outfit(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          // Next milestone
          _buildNextMilestoneChip(),
        ],
      ),
    );
  }

  Widget _buildNextMilestoneChip() {
    final next = CityMilestone.all
        .cast<CityMilestone?>()
        .firstWhere((m) => !m!.isUnlocked(_balance), orElse: () => null);

    if (next == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.tertiary.withOpacity(0.15),
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          border: Border.all(color: AppTheme.tertiary.withOpacity(0.3)),
        ),
        child: Text(
          '🏆 Complete!',
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppTheme.tertiary,
          ),
        ),
      );
    }

    final remaining = next.threshold - _balance;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated.withOpacity(0.5),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: next.gradientColors[0].withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            '₹${_formatAmount(remaining)}',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: next.gradientColors[0],
            ),
          ),
          Text(
            'to ${next.name}',
            style: GoogleFonts.inter(
              fontSize: 9,
              color: AppTheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMilestoneProgress() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: AppTheme.glassCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Milestone Progress',
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          // Progress track
          SizedBox(
            height: 56,
            child: Row(
              children: List.generate(CityMilestone.all.length, (i) {
                final m = CityMilestone.all[i];
                final unlocked = m.isUnlocked(_balance);
                final isLast = i == CityMilestone.all.length - 1;
                return Expanded(
                  child: Row(
                    children: [
                      // Milestone node
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: unlocked
                                  ? LinearGradient(colors: m.gradientColors)
                                  : null,
                              color: unlocked ? null : AppTheme.surfaceElevated,
                              border: Border.all(
                                color: unlocked
                                    ? m.gradientColors[0]
                                    : AppTheme.onSurfaceVariant.withOpacity(0.3),
                                width: 1.5,
                              ),
                              boxShadow: unlocked
                                  ? [
                                      BoxShadow(
                                        color: m.gradientColors[0]
                                            .withOpacity(0.3),
                                        blurRadius: 6,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Center(
                              child: unlocked
                                  ? const Icon(Icons.check_rounded,
                                      size: 14, color: Colors.white)
                                  : Text(
                                      m.emoji,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '₹${_formatAmountShort(m.threshold)}',
                            style: GoogleFonts.inter(
                              fontSize: 8,
                              fontWeight: FontWeight.w600,
                              color: unlocked
                                  ? m.gradientColors[0]
                                  : AppTheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      // Connector line
                      if (!isLast)
                        Expanded(
                          child: Container(
                            height: 2,
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: _isConnectorFilled(i)
                                  ? AppTheme.primary.withOpacity(0.5)
                                  : AppTheme.surfaceElevated,
                              borderRadius: BorderRadius.circular(1),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  bool _isConnectorFilled(int index) {
    if (index + 1 >= CityMilestone.all.length) return false;
    return CityMilestone.all[index + 1].isUnlocked(_balance);
  }

  Widget _buildAddFundsButton() {
    return AnimatedBuilder(
      animation: _fabPulse,
      builder: (context, child) {
        return Transform.scale(
          scale: _fabScale.value,
          child: child,
        );
      },
      child: GestureDetector(
        onTap: _addFunds,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withOpacity(0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_rounded, color: AppTheme.surface, size: 22),
              const SizedBox(width: 8),
              Text(
                'Add Funds  +₹100',
                style: GoogleFonts.outfit(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.surface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatAmount(int amount) {
    if (amount >= 100000) {
      return '${(amount / 1000).toStringAsFixed(1)}k';
    }
    // Add commas for Indian numbering
    final str = amount.toString();
    if (str.length <= 3) return str;
    final last3 = str.substring(str.length - 3);
    final rest = str.substring(0, str.length - 3);
    final formatted = StringBuffer();
    for (int i = rest.length - 1; i >= 0; i--) {
      formatted.write(rest[rest.length - 1 - i]);
      if (i > 0 && (rest.length - 1 - i) % 2 == (rest.length % 2 == 0 ? 0 : 1)) {
        // simplified: just comma after first pair from right
      }
    }
    return '$rest,$last3';
  }

  String _formatAmountShort(int amount) {
    if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(amount % 1000 == 0 ? 0 : 1)}k';
    }
    return amount.toString();
  }
}
