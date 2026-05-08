import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import 'pages/login_page.dart';

void main() {
  runApp(const BlueMeshApp());
}

class BlueMeshApp extends StatelessWidget {
  const BlueMeshApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BlueMesh — Connected When It Counts',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F1215),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF8BA898),
          secondary: Color(0xFFB8C5A2),
          surface: Color(0xFF0F1215),
        ),
        textTheme: GoogleFonts.interTextTheme(
          ThemeData.dark().textTheme,
        ),
      ),
      home: const LandingPage(),
    );
  }
}

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> with TickerProviderStateMixin {
  late final ScrollController _scrollController;
  double _scrollOffset = 0;

  // Animation controllers for feature sections
  late final AnimationController _feature1Controller;
  late final AnimationController _feature2Controller;
  bool _feature1Visible = false;
  bool _feature2Visible = false;

  final GlobalKey _feature1Key = GlobalKey();
  final GlobalKey _feature2Key = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);

    _feature1Controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _feature2Controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  void _onScroll() {
    setState(() {
      _scrollOffset = _scrollController.offset;
    });
    _checkVisibility();
  }

  void _checkVisibility() {
    final screenHeight = MediaQuery.of(context).size.height;
    final scrollPos = _scrollController.offset;

    // Check feature 1
    if (!_feature1Visible) {
      final renderBox1 = _feature1Key.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox1 != null) {
        final position1 = renderBox1.localToGlobal(Offset.zero).dy;
        if (position1 < screenHeight * 0.8) {
          _feature1Visible = true;
          _feature1Controller.forward();
        }
      }
    }

    // Check feature 2
    if (!_feature2Visible) {
      final renderBox2 = _feature2Key.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox2 != null) {
        final position2 = renderBox2.localToGlobal(Offset.zero).dy;
        if (position2 < screenHeight * 0.8) {
          _feature2Visible = true;
          _feature2Controller.forward();
        }
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _feature1Controller.dispose();
    _feature2Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            _buildHeroSection(context),
            _buildFeatureSection1(context),
            _buildFeatureSection2(context),
            _buildBandSection(context),
            _buildStatisticsSection(context),
            _buildSafetyFeaturesSection(context),
            _buildTestimonialsSection(context),
            _buildUseCasesSection(context),
            _buildFAQSection(context),
            _buildContactSection(context),
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  // ─── Hero Section ─────────────────────────────────────────────────────
  Widget _buildHeroSection(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    // Parallax: image moves at half scroll speed
    final parallaxOffset = _scrollOffset * 0.4;

    return SizedBox(
      height: screenHeight,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // Parallax hero image
          Positioned(
            top: -parallaxOffset,
            left: 0,
            right: 0,
            child: SizedBox(
              height: screenHeight * 1.3,
              child: Image.asset(
                'assets/images/heroimage.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.center,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),

          // Gradient overlay — blends from transparent to dark at bottom
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.15),
                    Colors.black.withValues(alpha: 0.0),
                    Colors.black.withValues(alpha: 0.25),
                    const Color(0xFF0F1215).withValues(alpha: 0.95),
                  ],
                  stops: const [0.0, 0.3, 0.65, 1.0],
                ),
              ),
            ),
          ),

          // Translucent hero text at top
          Positioned(
            top: screenHeight * 0.08,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'connected',
                style: GoogleFonts.outfit(
                  fontSize: screenWidth < 600 ? 42 : 72,
                  fontWeight: FontWeight.w200,
                  color: Colors.white.withValues(alpha: 0.18),
                  letterSpacing: 18,
                  height: 1.0,
                ),
              ),
            ),
          ),

          // Main hero content — centered
          Positioned(
            bottom: screenHeight * 0.12,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // BlueMesh logo text
                Text(
                  'BLUEMESH',
                  style: GoogleFonts.outfit(
                    fontSize: screenWidth < 600 ? 14 : 16,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF8BA898),
                    letterSpacing: 8,
                  ),
                ),
                const SizedBox(height: 20),
                // Tagline
                Text(
                  'Connected When\nIt Counts',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    fontSize: screenWidth < 600 ? 38 : 64,
                    fontWeight: FontWeight.w300,
                    color: Colors.white.withValues(alpha: 0.92),
                    height: 1.15,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 24),
                // Subtitle
                Text(
                  'Your safety companion for the trails ahead.',
                  style: GoogleFonts.inter(
                    fontSize: screenWidth < 600 ? 14 : 17,
                    fontWeight: FontWeight.w300,
                    color: Colors.white.withValues(alpha: 0.50),
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 40),
                // Login button
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const LoginPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8BA898),
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth < 600 ? 24 : 32,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: Text(
                    'Admin Login',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                // Scroll indicator
                _buildScrollIndicator(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScrollIndicator() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1500),
      builder: (context, value, child) {
        return Opacity(
          opacity: (math.sin(value * math.pi * 2) * 0.3 + 0.7).clamp(0.0, 1.0),
          child: child,
        );
      },
      child: Column(
        children: [
          Container(
            width: 1,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0.0),
                  Colors.white.withValues(alpha: 0.3),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Colors.white.withValues(alpha: 0.3),
            size: 20,
          ),
        ],
      ),
    );
  }

  // ─── Feature Section 1: Image Left, Text Right ────────────────────────
  Widget _buildFeatureSection1(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 900;

    return Container(
      key: _feature1Key,
      color: const Color(0xFF0F1215),
      padding: EdgeInsets.symmetric(
        horizontal: isNarrow ? 24 : 80,
        vertical: isNarrow ? 60 : 120,
      ),
      child: AnimatedBuilder(
        animation: _feature1Controller,
        builder: (context, child) {
          final slideAnim = CurvedAnimation(
            parent: _feature1Controller,
            curve: Curves.easeOutCubic,
          );
          final opacity = slideAnim.value;
          final translateY = (1 - slideAnim.value) * 60;

          return Opacity(
            opacity: opacity,
            child: Transform.translate(
              offset: Offset(0, translateY),
              child: child,
            ),
          );
        },
        child: isNarrow
            ? Column(
                children: [
                  _buildFeatureImage('assets/images/cardimageone.jpg'),
                  const SizedBox(height: 40),
                  _buildFeatureText(
                    'Connected\nWhen It Counts',
                    'BlueMesh keeps your group linked through mesh networking technology — even where cell towers can\'t reach. Every step of the trail, every member accounted for.',
                    CrossAxisAlignment.center,
                  ),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 5,
                    child: _buildFeatureImage('assets/images/cardimageone.jpg'),
                  ),
                  const SizedBox(width: 80),
                  Expanded(
                    flex: 4,
                    child: _buildFeatureText(
                      'Connected\nWhen It Counts',
                      'BlueMesh keeps your group linked through mesh networking technology — even where cell towers can\'t reach. Every step of the trail, every member accounted for.',
                      CrossAxisAlignment.start,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ─── Feature Section 2: Text Left, Image Right ────────────────────────
  Widget _buildFeatureSection2(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 900;

    return Container(
      key: _feature2Key,
      color: const Color(0xFF0F1215),
      padding: EdgeInsets.symmetric(
        horizontal: isNarrow ? 24 : 80,
        vertical: isNarrow ? 60 : 120,
      ),
      child: AnimatedBuilder(
        animation: _feature2Controller,
        builder: (context, child) {
          final slideAnim = CurvedAnimation(
            parent: _feature2Controller,
            curve: Curves.easeOutCubic,
          );
          final opacity = slideAnim.value;
          final translateY = (1 - slideAnim.value) * 60;

          return Opacity(
            opacity: opacity,
            child: Transform.translate(
              offset: Offset(0, translateY),
              child: child,
            ),
          );
        },
        child: isNarrow
            ? Column(
                children: [
                  _buildFeatureImage('assets/images/cardimag2.webp'),
                  const SizedBox(height: 40),
                  _buildFeatureText(
                    'Never Lose\nYour Pack',
                    'Real-time location sharing with your group, SOS alerts that propagate across the mesh, and offline maps that keep you oriented. Adventure with confidence.',
                    CrossAxisAlignment.center,
                  ),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 4,
                    child: _buildFeatureText(
                      'Never Lose\nYour Pack',
                      'Real-time location sharing with your group, SOS alerts that propagate across the mesh, and offline maps that keep you oriented. Adventure with confidence.',
                      CrossAxisAlignment.start,
                    ),
                  ),
                  const SizedBox(width: 80),
                  Expanded(
                    flex: 5,
                    child: _buildFeatureImage('assets/images/cardimag2.webp'),
                  ),
                ],
              ),
      ),
    );
  }

  // ─── Shared Widgets ───────────────────────────────────────────────────
  Widget _buildFeatureImage(String assetPath) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Image.asset(
          assetPath,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }

  Widget _buildFeatureText(
    String title,
    String description,
    CrossAxisAlignment alignment,
  ) {
    return Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Accent line
        Container(
          width: 40,
          height: 2,
          decoration: BoxDecoration(
            color: const Color(0xFF8BA898).withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(1),
          ),
        ),
        const SizedBox(height: 28),
        // Title
        Text(
          title,
          textAlign: alignment == CrossAxisAlignment.center
              ? TextAlign.center
              : TextAlign.left,
          style: GoogleFonts.outfit(
            fontSize: 40,
            fontWeight: FontWeight.w300,
            color: Colors.white.withValues(alpha: 0.90),
            height: 1.2,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 20),
        // Description
        Text(
          description,
          textAlign: alignment == CrossAxisAlignment.center
              ? TextAlign.center
              : TextAlign.left,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w300,
            color: Colors.white.withValues(alpha: 0.45),
            height: 1.7,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  // ─── Band/Product Section ─────────────────────────────────────────────
  Widget _buildBandSection(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 900;

    return Container(
      color: const Color(0xFF0F1215),
      padding: EdgeInsets.symmetric(
        horizontal: isNarrow ? 24 : 80,
        vertical: isNarrow ? 60 : 120,
      ),
      child: Column(
        children: [
          // Section title
          Text(
            'The BlueMesh Band',
            style: GoogleFonts.outfit(
              fontSize: isNarrow ? 32 : 56,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.90),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Engineered for adventure. Built for safety.',
            style: GoogleFonts.inter(
              fontSize: isNarrow ? 14 : 18,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.45),
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 80),

          // Product showcase
          if (isNarrow)
            Column(
              children: [
                _buildBandCard(),
                const SizedBox(height: 40),
                _buildBandFeatures(),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 5,
                  child: _buildBandCard(),
                ),
                const SizedBox(width: 80),
                Expanded(
                  flex: 4,
                  child: _buildBandFeatures(),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildBandCard() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFF8BA898).withValues(alpha: 0.3),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1A1F24).withValues(alpha: 0.8),
            const Color(0xFF0F1215),
          ],
        ),
      ),
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF8BA898).withValues(alpha: 0.2),
                  const Color(0xFF8BA898).withValues(alpha: 0.05),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                Icons.watch,
                size: 120,
                color: const Color(0xFF8BA898).withValues(alpha: 0.6),
              ),
            ),
          ),
          const SizedBox(height: 30),
          Text(
            'BlueMesh Band',
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.w400,
              color: Colors.white.withValues(alpha: 0.90),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Lightweight, durable, and always connected',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.45),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBandFeatures() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildBandFeatureItem(
          'Mesh Network',
          'Direct device-to-device communication without relying on cellular networks',
        ),
        const SizedBox(height: 32),
        _buildBandFeatureItem(
          'SOS Alerts',
          'Instantly alert your group in emergencies with a single tap',
        ),
        const SizedBox(height: 32),
        _buildBandFeatureItem(
          'GPS Tracking',
          'Real-time location sharing with offline map support',
        ),
        const SizedBox(height: 32),
        _buildBandFeatureItem(
          'Multi-Day Battery',
          'Up to 7 days of continuous operation on a single charge',
        ),
      ],
    );
  }

  Widget _buildBandFeatureItem(String title, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: const Color(0xFF8BA898),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Text(
            description,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.45),
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  // ─── Statistics Section ──────────────────────────────────────────────
  Widget _buildStatisticsSection(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 900;

    return Container(
      color: const Color(0xFF0F1215),
      padding: EdgeInsets.symmetric(
        horizontal: isNarrow ? 24 : 48,
        vertical: isNarrow ? 40 : 60,
      ),
      child: Column(
        children: [
          // Section title
          Text(
            'Trusted by Adventurers',
            style: GoogleFonts.outfit(
              fontSize: isNarrow ? 32 : 56,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.90),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 40),

          // Statistics grid
          if (isNarrow)
            Column(
              children: [
                _buildStatCard('10,000+', 'Active Users'),
                const SizedBox(height: 20),
                _buildStatCard('500+', 'Mountains Covered'),
                const SizedBox(height: 20),
                _buildStatCard('99.9%', 'Network Uptime'),
                const SizedBox(height: 20),
                _buildStatCard('47', 'Countries'),
              ],
            )
          else
            Row(
              children: [
                Expanded(child: _buildStatCard('10,000+', 'Active Users')),
                const SizedBox(width: 30),
                Expanded(child: _buildStatCard('500+', 'Mountains Covered')),
                const SizedBox(width: 30),
                Expanded(child: _buildStatCard('99.9%', 'Network Uptime')),
                const SizedBox(width: 30),
                Expanded(child: _buildStatCard('47', 'Countries')),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFF8BA898).withValues(alpha: 0.2),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFF1A1F24).withValues(alpha: 0.5),
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 48,
              fontWeight: FontWeight.w300,
              color: const Color(0xFF8BA898),
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.45),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Safety Features Deep Dive Section ────────────────────────────────
  Widget _buildSafetyFeaturesSection(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 900;

    return Container(
      color: const Color(0xFF0F1215),
      padding: EdgeInsets.symmetric(
        horizontal: isNarrow ? 24 : 48,
        vertical: isNarrow ? 40 : 60,
      ),
      child: Column(
        children: [
          // Section title
          Text(
            'How It Works',
            style: GoogleFonts.outfit(
              fontSize: isNarrow ? 32 : 56,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.90),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Understanding BlueMesh technology',
            style: GoogleFonts.inter(
              fontSize: isNarrow ? 14 : 18,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.45),
            ),
          ),
          const SizedBox(height: 80),

          // Features grid
          if (isNarrow)
            Column(
              children: [
                _buildTechFeature(
                  'Mesh Networking',
                  'Devices connect directly to each other, creating a resilient network that works even without cellular coverage.',
                  Icons.cloud_off_outlined,
                ),
                const SizedBox(height: 40),
                _buildTechFeature(
                  'Intelligent Routing',
                  'Messages automatically find the fastest path through the network, ensuring reliable communication.',
                  Icons.router_outlined,
                ),
                const SizedBox(height: 40),
                _buildTechFeature(
                  'SOS Propagation',
                  'Emergency alerts instantly cascade through the entire mesh network to reach everyone simultaneously.',
                  Icons.emergency_outlined,
                ),
                const SizedBox(height: 40),
                _buildTechFeature(
                  'Offline Maps',
                  'Download maps before you go. Navigate with confidence even when connectivity drops.',
                  Icons.map_outlined,
                ),
              ],
            )
          else
            Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildTechFeature(
                        'Mesh Networking',
                        'Devices connect directly to each other, creating a resilient network that works even without cellular coverage.',
                        Icons.cloud_off_outlined,
                      ),
                    ),
                    const SizedBox(width: 60),
                    Expanded(
                      child: _buildTechFeature(
                        'Intelligent Routing',
                        'Messages automatically find the fastest path through the network, ensuring reliable communication.',
                        Icons.router_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 60),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildTechFeature(
                        'SOS Propagation',
                        'Emergency alerts instantly cascade through the entire mesh network to reach everyone simultaneously.',
                        Icons.emergency_outlined,
                      ),
                    ),
                    const SizedBox(width: 60),
                    Expanded(
                      child: _buildTechFeature(
                        'Offline Maps',
                        'Download maps before you go. Navigate with confidence even when connectivity drops.',
                        Icons.map_outlined,
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTechFeature(String title, String description, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFF8BA898).withValues(alpha: 0.3),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(8),
            color: const Color(0xFF8BA898).withValues(alpha: 0.08),
          ),
          child: Icon(
            icon,
            size: 28,
            color: const Color(0xFF8BA898),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.90),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          description,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w300,
            color: Colors.white.withValues(alpha: 0.45),
            height: 1.7,
          ),
        ),
      ],
    );
  }

  // ─── Testimonials Section ─────────────────────────────────────────────
  Widget _buildTestimonialsSection(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 900;

    return Container(
      color: const Color(0xFF0F1215),
      padding: EdgeInsets.symmetric(
        horizontal: isNarrow ? 24 : 48,
        vertical: isNarrow ? 40 : 60,
      ),
      child: Column(
        children: [
          Text(
            'Stories from the Trail',
            style: GoogleFonts.outfit(
              fontSize: isNarrow ? 32 : 56,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.90),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Real experiences from our community',
            style: GoogleFonts.inter(
              fontSize: isNarrow ? 14 : 18,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.45),
            ),
          ),
          const SizedBox(height: 40),

          if (isNarrow)
            Column(
              children: [
                _buildTestimonialCard(
                  '"BlueMesh literally saved our expedition. When we got separated in the canyon, we could still communicate instantly."',
                  'Sarah Chen',
                  'Mountain Guide, Colorado',
                  '⭐⭐⭐⭐⭐',
                ),
                const SizedBox(height: 25),
                _buildTestimonialCard(
                  '"Finally, a solution that works where it matters most. No more worrying about losing my group."',
                  'Marcus Rodriguez',
                  'Adventure Travel Blogger',
                  '⭐⭐⭐⭐⭐',
                ),
                const SizedBox(height: 25),
                _buildTestimonialCard(
                  '"The offline maps feature is a game-changer. My whole team stays connected even in dead zones."',
                  'Elena Kowalski',
                  'Professional Expedition Leader',
                  '⭐⭐⭐⭐⭐',
                ),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildTestimonialCard(
                    '"BlueMesh literally saved our expedition. When we got separated in the canyon, we could still communicate instantly."',
                    'Sarah Chen',
                    'Mountain Guide, Colorado',
                    '⭐⭐⭐⭐⭐',
                  ),
                ),
                const SizedBox(width: 30),
                Expanded(
                  child: _buildTestimonialCard(
                    '"Finally, a solution that works where it matters most. No more worrying about losing my group."',
                    'Marcus Rodriguez',
                    'Adventure Travel Blogger',
                    '⭐⭐⭐⭐⭐',
                  ),
                ),
                const SizedBox(width: 30),
                Expanded(
                  child: _buildTestimonialCard(
                    '"The offline maps feature is a game-changer. My whole team stays connected even in dead zones."',
                    'Elena Kowalski',
                    'Professional Expedition Leader',
                    '⭐⭐⭐⭐⭐',
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTestimonialCard(
    String quote,
    String name,
    String role,
    String rating,
  ) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFF8BA898).withValues(alpha: 0.2),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFF1A1F24).withValues(alpha: 0.5),
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            rating,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            quote,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.80),
              height: 1.8,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            name,
            style: GoogleFonts.outfit(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.90),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            role,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w300,
              color: const Color(0xFF8BA898).withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Use Cases Section ────────────────────────────────────────────────
  Widget _buildUseCasesSection(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 900;

    return Container(
      color: const Color(0xFF0F1215),
      padding: EdgeInsets.symmetric(
        horizontal: isNarrow ? 24 : 48,
        vertical: isNarrow ? 40 : 60,
      ),
      child: Column(
        children: [
          Text(
            'Built for Every Adventure',
            style: GoogleFonts.outfit(
              fontSize: isNarrow ? 32 : 56,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.90),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 80),

          if (isNarrow)
            Column(
              children: [
                _buildUseCaseItem('Group Hiking', 'Keep your entire group connected on the trail with real-time location sharing and group messaging.', Icons.group_outlined),
                const SizedBox(height: 40),
                _buildUseCaseItem('Solo Adventure', 'Explore confidently with offline maps and emergency SOS alerts that reach help no matter where you are.', Icons.person_outline),
                const SizedBox(height: 40),
                _buildUseCaseItem('Professional Expeditions', 'Enterprise-grade reliability for guiding companies, search & rescue teams, and expedition leaders.', Icons.business_center_outlined),
                const SizedBox(height: 40),
                _buildUseCaseItem('Emergency Response', 'Coordinate teams during disaster relief efforts with resilient mesh networking.', Icons.sos_outlined),
              ],
            )
          else
            Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildUseCaseItem('Group Hiking', 'Keep your entire group connected on the trail with real-time location sharing and group messaging.', Icons.group_outlined),
                    ),
                    const SizedBox(width: 80),
                    Expanded(
                      child: _buildUseCaseItem('Solo Adventure', 'Explore confidently with offline maps and emergency SOS alerts that reach help no matter where you are.', Icons.person_outline),
                    ),
                  ],
                ),
                const SizedBox(height: 80),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildUseCaseItem('Professional Expeditions', 'Enterprise-grade reliability for guiding companies, search & rescue teams, and expedition leaders.', Icons.business_center_outlined),
                    ),
                    const SizedBox(width: 80),
                    Expanded(
                      child: _buildUseCaseItem('Emergency Response', 'Coordinate teams during disaster relief efforts with resilient mesh networking.', Icons.sos_outlined),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildUseCaseItem(String title, String description, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF8BA898).withValues(alpha: 0.2),
                const Color(0xFF8BA898).withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 32,
            color: const Color(0xFF8BA898),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          style: GoogleFonts.outfit(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.90),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          description,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w300,
            color: Colors.white.withValues(alpha: 0.45),
            height: 1.7,
          ),
        ),
      ],
    );
  }

  // ─── FAQ Section ──────────────────────────────────────────────────────
  Widget _buildFAQSection(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 900;

    return Container(
      color: const Color(0xFF0F1215),
      padding: EdgeInsets.symmetric(
        horizontal: isNarrow ? 24 : 48,
        vertical: isNarrow ? 40 : 60,
      ),
      child: Column(
        children: [
          Text(
            'Frequently Asked Questions',
            style: GoogleFonts.outfit(
              fontSize: isNarrow ? 32 : 56,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.90),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Everything you need to know about BlueMesh',
            style: GoogleFonts.inter(
              fontSize: isNarrow ? 14 : 18,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.45),
            ),
          ),
          const SizedBox(height: 40),

          Container(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                _buildFAQItem(
                  'How far can the mesh network reach?',
                  'BlueMesh uses multi-hop mesh networking. The range depends on the number of devices in the network. With 10+ devices, you can achieve coverage over 5+ kilometers in open terrain.',
                ),
                const SizedBox(height: 24),
                _buildFAQItem(
                  'Does it work without cellular service?',
                  'Yes! BlueMesh is designed to work completely offline. Once paired with other BlueMesh devices, they communicate directly without needing any cellular or WiFi connection.',
                ),
                const SizedBox(height: 24),
                _buildFAQItem(
                  'How long does the battery last?',
                  'The BlueMesh Band provides up to 7 days of continuous operation in standard mode, or 14 days in eco mode with reduced update frequency.',
                ),
                const SizedBox(height: 24),
                _buildFAQItem(
                  'Can I use it internationally?',
                  'Absolutely. BlueMesh works in 47 countries and uses universal mesh protocols that don\'t depend on local carriers. Just pair your devices and you\'re ready to go.',
                ),
                const SizedBox(height: 24),
                _buildFAQItem(
                  'Is my location data secure?',
                  'Yes. All location data is encrypted end-to-end using military-grade AES-256 encryption. Data only exists on your devices and is never stored on cloud servers.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFF8BA898).withValues(alpha: 0.2),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFF1A1F24).withValues(alpha: 0.5),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            question,
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.90),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            answer,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.45),
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Contact Section ──────────────────────────────────────────────────
  Widget _buildContactSection(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 600;

    return Container(
      color: const Color(0xFF0F1215),
      padding: EdgeInsets.symmetric(
        horizontal: isNarrow ? 24 : 48,
        vertical: isNarrow ? 40 : 60,
      ),
      child: Column(
        children: [
          // Contact header
          Text(
            'Get in Touch',
            style: GoogleFonts.outfit(
              fontSize: isNarrow ? 36 : 64,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.90),
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Questions? We\'re here to help you prepare for your next adventure.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: isNarrow ? 14 : 18,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.45),
              letterSpacing: 0.3,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 60),

          // Contact methods grid
          if (isNarrow)
            Column(
              children: [
                _buildContactCard(
                  'Email',
                  'hello@bluemesh.io',
                  Icons.mail_outline_rounded,
                ),
                const SizedBox(height: 20),
                _buildContactCard(
                  'Support',
                  'support@bluemesh.io',
                  Icons.headset_mic_outlined,
                ),
                const SizedBox(height: 20),
                _buildContactCard(
                  'Social',
                  '@bluemesh',
                  Icons.share_outlined,
                ),
              ],
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: _buildContactCard(
                    'Email',
                    'hello@bluemesh.io',
                    Icons.mail_outline_rounded,
                  ),
                ),
                const SizedBox(width: 40),
                Expanded(
                  child: _buildContactCard(
                    'Support',
                    'support@bluemesh.io',
                    Icons.headset_mic_outlined,
                  ),
                ),
                const SizedBox(width: 40),
                Expanded(
                  child: _buildContactCard(
                    'Social',
                    '@bluemesh',
                    Icons.share_outlined,
                  ),
                ),
              ],
            ),

          const SizedBox(height: 80),

          // Newsletter signup
          _buildNewsletterSignup(isNarrow),
        ],
      ),
    );
  }

  Widget _buildContactCard(String label, String value, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFF8BA898).withValues(alpha: 0.2),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFF1A1F24).withValues(alpha: 0.5),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 32,
            color: const Color(0xFF8BA898).withValues(alpha: 0.6),
          ),
          const SizedBox(height: 16),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF8BA898).withValues(alpha: 0.7),
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewsletterSignup(bool isNarrow) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 500),
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFF8BA898).withValues(alpha: 0.2),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFF1A1F24).withValues(alpha: 0.5),
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Text(
            'Stay Updated',
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.90),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Subscribe to get updates on new features and product releases.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w300,
              color: Colors.white.withValues(alpha: 0.45),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: const Color(0xFF8BA898).withValues(alpha: 0.3),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(8),
              color: Colors.black.withValues(alpha: 0.3),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Enter your email',
                      hintStyle: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () {},
                    child: Icon(
                      Icons.send_rounded,
                      size: 20,
                      color: const Color(0xFF8BA898).withValues(alpha: 0.6),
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

  // ─── Footer ───────────────────────────────────────────────────────────
  Widget _buildFooter(BuildContext context) {
    return Container(
      color: const Color(0xFF0F1215),
      padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 60),
      child: Column(
        children: [
          // Divider line
          Container(
            width: double.infinity,
            height: 1,
            color: Colors.white.withValues(alpha: 0.06),
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'BLUEMESH',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF8BA898).withValues(alpha: 0.7),
                  letterSpacing: 5,
                ),
              ),
              Text(
                '© 2026 BlueMesh. All rights reserved.',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  color: Colors.white.withValues(alpha: 0.25),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
