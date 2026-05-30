import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late List<Animation<double>> _itemAnimations;

  final List<Map<String, dynamic>> _posts = [
    {
      'username': 'alex_coder',
      'time': '2m ago',
      'avatarColor': Colors.purpleAccent,
      'content': 'Just completed the splash screen challenge! The @ drawing path metric animation and particle sparks make the startup experience feel so premium. 🚀✨ #FlutterDev',
      'likes': 42,
      'replies': 3,
      'isLiked': true,
    },
    {
      'username': 'design_guru',
      'time': '1h ago',
      'avatarColor': Colors.cyanAccent,
      'content': 'Dark backgrounds with glassmorphism and subtle neon gradients (Fuchsia/Pink & Cyan) are the peak of modern mobile aesthetic. What do you think of this theme?',
      'likes': 128,
      'replies': 18,
      'isLiked': false,
    },
    {
      'username': 'flutter_weekly',
      'time': '4h ago',
      'avatarColor': Colors.amberAccent,
      'content': 'Pro tip: When animating paths in Flutter, using PathMetric and extractPath lets you draw outlines dynamically at 60fps with absolute precision.',
      'likes': 89,
      'replies': 7,
      'isLiked': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // Staggered list item fade-in/slide-up animations
    _itemAnimations = List.generate(
      _posts.length + 1, // Header + posts
      (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _fadeController,
          curve: Interval(
            index * 0.15,
            index * 0.15 + 0.4,
            curve: Curves.easeOutCubic,
          ),
        ),
      ),
    );

    // Start entrance animations
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFFD946EF);
    final Color accentColor = const Color(0xFF06B6D4);

    return Scaffold(
      backgroundColor: const Color(0xFF030712), // Deep black-blue matching splash
      body: SafeArea(
        child: Column(
          children: [
            // --- PREMIUM APP BAR ---
            _buildAppBar(primaryColor, accentColor),
            
            // --- FEED LIST ---
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  // Animated Welcome/Hero Card
                  AnimatedBuilder(
                    animation: _fadeController,
                    builder: (context, child) {
                      final anim = _itemAnimations[0];
                      return Transform.translate(
                        offset: Offset(0, 30 * (1 - anim.value)),
                        child: Opacity(
                          opacity: anim.value,
                          child: child,
                        ),
                      );
                    },
                    child: _buildHeroCard(primaryColor, accentColor),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Section Title
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 12),
                    child: Text(
                      'Trending in your Loop',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  // Feed Posts
                  ...List.generate(_posts.length, (index) {
                    final post = _posts[index];
                    return AnimatedBuilder(
                      animation: _fadeController,
                      builder: (context, child) {
                        final anim = _itemAnimations[index + 1];
                        return Transform.translate(
                          offset: Offset(0, 40 * (1 - anim.value)),
                          child: Opacity(
                            opacity: anim.value,
                            child: child,
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: _buildPostCard(post, primaryColor, accentColor, index),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(primaryColor),
    );
  }

  Widget _buildAppBar(Color primaryColor, Color accentColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A).withOpacity(0.3),
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withOpacity(0.05),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Styled static @ loop logo
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [primaryColor, accentColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Text(
                  '@',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'LOOP',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          // AppBar Icons
          Row(
            children: [
              _buildAppBarIcon(Icons.search),
              const SizedBox(width: 12),
              _buildAppBarIcon(Icons.notifications_outlined),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAppBarIcon(IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white.withOpacity(0.9), size: 20),
        onPressed: () {},
        constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildHeroCard(Color primaryColor, Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            primaryColor.withOpacity(0.15),
            accentColor.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.star, color: primaryColor, size: 20),
              const SizedBox(width: 8),
              const Text(
                'WELCOME TO THE FUTURE',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Splash Screen Loaded Successfully!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Enjoy the customized @ logo painting animation, neon path rendering, and interactive particle engine built purely in Flutter.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostCard(Map<String, dynamic> post, Color primaryColor, Color accentColor, int index) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A).withOpacity(0.4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.05),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Post Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: post['avatarColor'],
                    child: Text(
                      post['username'].substring(0, 1).toUpperCase(),
                      style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '@${post['username']}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        post['time'],
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              IconButton(
                icon: Icon(Icons.more_horiz, color: Colors.white.withOpacity(0.5)),
                onPressed: () {},
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Post Content
          Text(
            post['content'],
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Action Buttons
          Row(
            children: [
              // Like
              GestureDetector(
                onTap: () {
                  setState(() {
                    post['isLiked'] = !post['isLiked'];
                    if (post['isLiked']) {
                      post['likes']++;
                    } else {
                      post['likes']--;
                    }
                  });
                },
                child: Row(
                  children: [
                    Icon(
                      post['isLiked'] ? Icons.favorite : Icons.favorite_border,
                      color: post['isLiked'] ? primaryColor : Colors.white.withOpacity(0.6),
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${post['likes']}',
                      style: TextStyle(
                        color: post['isLiked'] ? primaryColor : Colors.white.withOpacity(0.6),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(width: 24),
              
              // Comments
              Row(
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    color: Colors.white.withOpacity(0.6),
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${post['replies']}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(width: 24),
              
              // Share
              Icon(
                Icons.share_outlined,
                color: Colors.white.withOpacity(0.6),
                size: 18,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(Color primaryColor) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A).withOpacity(0.6),
        border: Border(
          top: BorderSide(
            color: Colors.white.withOpacity(0.05),
            width: 1,
          ),
        ),
      ),
      child: BottomNavigationBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.white.withOpacity(0.4),
        showSelectedLabels: false,
        showUnselectedLabels: false,
        currentIndex: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_filled, size: 24),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search, size: 24),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_box_outlined, size: 24),
            label: 'Write',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border_rounded, size: 24),
            label: 'Activity',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded, size: 24),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
