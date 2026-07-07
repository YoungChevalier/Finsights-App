import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/social_feed_item.dart';
import '../services/social_feed_provider.dart';
import '../services/mock_social_feed_provider.dart';
import '../theme/app_theme.dart';

/// Social activity feed showing chronological friend actions with reactions.
class SocialFeedScreen extends StatefulWidget {
  const SocialFeedScreen({super.key});

  @override
  State<SocialFeedScreen> createState() => _SocialFeedScreenState();
}

class _SocialFeedScreenState extends State<SocialFeedScreen> {
  final SocialFeedProvider _provider = MockSocialFeedProvider();

  List<SocialFeedItem> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFeed();
  }

  Future<void> _loadFeed() async {
    final items = await _provider.getFeed();
    if (mounted) {
      setState(() {
        _items = items;
        _isLoading = false;
      });
    }
  }

  Future<void> _refresh() async {
    final items = await _provider.refreshFeed();
    if (mounted) {
      setState(() => _items = items);
    }
  }

  Future<void> _onFireReaction(String itemId) async {
    await _provider.toggleFireReaction(itemId);
    if (mounted) setState(() {});
  }

  Future<void> _onClapReaction(String itemId) async {
    await _provider.toggleClapReaction(itemId);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.surfaceGradient),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: AppTheme.spacingSm),
              _buildTopBar(),
              const SizedBox(height: AppTheme.spacingMd),
              Expanded(
                child: _isLoading ? _buildLoading() : _buildFeed(),
              ),
            ],
          ),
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
              'Activity Feed',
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
          // Live indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF00E676).withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusXl),
              border: Border.all(
                color: const Color(0xFF00E676).withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF00E676),
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  'Live',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF00E676),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeed() {
    return RefreshIndicator(
      onRefresh: _refresh,
      color: AppTheme.primary,
      backgroundColor: AppTheme.surfaceVariant,
      child: ListView.builder(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
        itemCount: _items.length,
        itemBuilder: (context, index) {
          return _SocialFeedCard(
            item: _items[index],
            index: index,
            onFireReaction: _onFireReaction,
            onClapReaction: _onClapReaction,
          );
        },
      ),
    );
  }
}

/// A single social feed activity card with reactions.
class _SocialFeedCard extends StatefulWidget {
  final SocialFeedItem item;
  final int index;
  final Future<void> Function(String) onFireReaction;
  final Future<void> Function(String) onClapReaction;

  const _SocialFeedCard({
    required this.item,
    required this.index,
    required this.onFireReaction,
    required this.onClapReaction,
  });

  @override
  State<_SocialFeedCard> createState() => _SocialFeedCardState();
}

class _SocialFeedCardState extends State<_SocialFeedCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<Offset> _slideAnim;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    ));
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeOut),
    );
    Future.delayed(Duration(milliseconds: 80 * widget.index), () {
      if (mounted) _entranceController.forward();
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return SlideTransition(
      position: _slideAnim,
      child: FadeTransition(
        opacity: _fadeAnim,
        child: Container(
          margin: const EdgeInsets.only(bottom: AppTheme.spacingSm + 4),
          decoration: BoxDecoration(
            color: item.isCurrentUser
                ? AppTheme.primary.withOpacity(0.06)
                : AppTheme.surfaceVariant.withOpacity(0.5),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: item.isCurrentUser
                  ? AppTheme.primary.withOpacity(0.15)
                  : item.accentColors[0].withOpacity(0.08),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main content
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: item.avatarColor.withOpacity(0.15),
                        border: Border.all(
                          color: item.avatarColor.withOpacity(0.4),
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          item.avatarLetter,
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: item.avatarColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Text content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title line
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: item.username,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: item.isCurrentUser
                                        ? AppTheme.primary
                                        : AppTheme.onSurface,
                                  ),
                                ),
                                TextSpan(
                                  text: ' ${item.title}',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    color: AppTheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Subtitle
                          if (item.subtitle != null) ...[
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    item.accentColors[0].withOpacity(0.1),
                                    item.accentColors[1].withOpacity(0.05),
                                  ],
                                ),
                                borderRadius:
                                    BorderRadius.circular(AppTheme.radiusSm),
                                border: Border.all(
                                  color:
                                      item.accentColors[0].withOpacity(0.15),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    item.icon,
                                    size: 14,
                                    color: item.accentColors[0],
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      item.subtitle!,
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        color: item.accentColors[0]
                                            .withOpacity(0.9),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 4),
                          // Timestamp
                          Text(
                            item.timeAgo,
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: AppTheme.onSurfaceVariant.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Reaction bar
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.surface.withOpacity(0.3),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(AppTheme.radiusMd),
                  ),
                ),
                child: Row(
                  children: [
                    _ReactionButton(
                      emoji: '🔥',
                      count: item.fireReactions,
                      isActive: item.hasReactedFire,
                      onTap: () => widget.onFireReaction(item.id),
                    ),
                    const SizedBox(width: 10),
                    _ReactionButton(
                      emoji: '👏',
                      count: item.clapReactions,
                      isActive: item.hasReactedClap,
                      onTap: () => widget.onClapReaction(item.id),
                    ),
                    const Spacer(),
                    // Share / comment hint
                    Icon(
                      Icons.reply_rounded,
                      size: 16,
                      color: AppTheme.onSurfaceVariant.withOpacity(0.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An individual reaction button with emoji, count, and toggle state.
class _ReactionButton extends StatefulWidget {
  final String emoji;
  final int count;
  final bool isActive;
  final VoidCallback onTap;

  const _ReactionButton({
    required this.emoji,
    required this.count,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_ReactionButton> createState() => _ReactionButtonState();
}

class _ReactionButtonState extends State<_ReactionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceController;
  late final Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _bounceAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 0.9), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(
      parent: _bounceController,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  void _handleTap() {
    _bounceController.forward(from: 0.0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: widget.isActive
              ? AppTheme.primary.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          border: Border.all(
            color: widget.isActive
                ? AppTheme.primary.withOpacity(0.25)
                : Colors.white.withOpacity(0.08),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _bounceController,
              builder: (context, child) {
                return Transform.scale(
                  scale: _bounceAnim.value,
                  child: child,
                );
              },
              child: Text(widget.emoji, style: const TextStyle(fontSize: 15)),
            ),
            const SizedBox(width: 4),
            Text(
              '${widget.count}',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: widget.isActive
                    ? AppTheme.primary
                    : AppTheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
