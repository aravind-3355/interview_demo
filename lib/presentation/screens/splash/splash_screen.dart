import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../bloc/splash/splash_bloc.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  static const routeName = '/splash';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // ── Animation controllers ────────────────────────────────────────────────
  late final AnimationController _logoController;
  late final AnimationController _textController;
  late final AnimationController _shimmerController;

  // Logo animations
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;

  // Text animations
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;

  // Shimmer overlay
  late final Animation<double> _shimmerOpacity;

  @override
  void initState() {
    super.initState();

    // Logo: fade + scale-in over 900 ms
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _logoScale = CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeOutBack,
    );
    _logoOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeIn));

    // Text: fade + slide-up, starts after 600 ms
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _textOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _textController, curve: Curves.easeIn));
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _textController, curve: Curves.easeOut));

    // Shimmer pulse on logo (loops)
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _shimmerOpacity = Tween<double>(begin: 0.0, end: 0.18).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );

    // Kick off sequence
    _runAnimations();

    // Trigger BLoC
    context.read<SplashBloc>().add(const SplashStarted());
  }

  Future<void> _runAnimations() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 600));
    _textController.forward();
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  // ── Navigation helper ────────────────────────────────────────────────────
  void _navigate(BuildContext context, String route) {
    Navigator.of(context).pushReplacementNamed(route);
  }

  // ── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashBloc, SplashState>(
      listener: (context, state) {
        if (state is SplashNavigateToHome) {
          _navigate(context, '/home');
        } else if (state is SplashNavigateToLogin) {
          _navigate(context, '/login');
        } else if (state is SplashError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: ${state.message}')));
        }
      },
      child: Scaffold(
        body: _SplashBody(
          logoScale: _logoScale,
          logoOpacity: _logoOpacity,
          textOpacity: _textOpacity,
          textSlide: _textSlide,
          shimmerOpacity: _shimmerOpacity,
        ),
      ),
    );
  }
}

// ── Stateless body (pure UI) ─────────────────────────────────────────────────
class _SplashBody extends StatelessWidget {
  const _SplashBody({
    required this.logoScale,
    required this.logoOpacity,
    required this.textOpacity,
    required this.textSlide,
    required this.shimmerOpacity,
  });

  final Animation<double> logoScale;
  final Animation<double> logoOpacity;
  final Animation<double> textOpacity;
  final Animation<Offset> textSlide;
  final Animation<double> shimmerOpacity;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // ── 1. Warm gradient background ──────────────────────────────────
        // _buildBackground(),

        // ── 2. Full background SVG (landscape scene) ─────────────────────
        Positioned.fill(
          child: Image.asset(AppSvg.backgroundPng, fit: BoxFit.cover),
        ),

        // ── 3. Centre content ────────────────────────────────────────────
        // _buildCentreContent(),

        // ── 4. Bottom silhouette SVG strip ───────────────────────────────
        Image.asset(
          AppSvg.silhouettePng, // Frame_2085664278.svg renamed
          fit: BoxFit.none,
          // width: MediaQuery.of(context).size.width / 2,
          // height: 300,
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            margin: EdgeInsets.only(bottom: 10),
            child: FadeTransition(
              opacity: textOpacity,
              child: const _LoadingDots(),
            ),
          ),
        ),

        // ── 5. Shimmer vignette overlay ──────────────────────────────────
        AnimatedBuilder(
          animation: shimmerOpacity,
          builder: (_, __) => IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 1.4,
                  colors: [
                    Colors.white.withOpacity(shimmerOpacity.value),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.35, 0.70, 1.0],
          colors: [
            Color(0xFFFFF4E0), // warm cream top
            Color(0xFFFFE4A0), // golden mid
            Color(0xFFE8C87A), // amber lower
            Color(0xFFC9A84C), // deep gold base
          ],
        ),
      ),
    );
  }

  Widget _buildCentreContent() {
    return SafeArea(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(flex: 2),

          // ── Logo ──────────────────────────────────────────────────────
          ScaleTransition(
            scale: logoScale,
            child: FadeTransition(opacity: logoOpacity, child: _LogoWidget()),
          ),

          const SizedBox(height: 28),

          // ── Text block ────────────────────────────────────────────────
          SlideTransition(
            position: textSlide,
            child: FadeTransition(
              opacity: textOpacity,
              child: const _TitleBlock(),
            ),
          ),

          const Spacer(flex: 3),

          // ── Loading indicator ─────────────────────────────────────────
          FadeTransition(opacity: textOpacity, child: const _LoadingDots()),

          const SizedBox(height: 48),
        ],
      ),
    );
  }
}

// ── Logo widget ──────────────────────────────────────────────────────────────
class _LogoWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 148,
      height: 148,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.transparent,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B3A0F).withOpacity(0.15),
            blurRadius: 32,
            spreadRadius: 4,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/logo.png', // Odisha government seal
          fit: BoxFit.contain,
          // Fallback placeholder while asset is not added:
          errorBuilder: (_, __, ___) => _LogoPlaceholder(),
        ),
      ),
    );
  }
}

/// Placeholder rendered when the logo asset is missing (dev convenience).
class _LogoPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF8B3A0F), width: 2.5),
        color: Colors.white.withOpacity(0.6),
      ),
      child: const Center(
        child: Icon(Icons.account_balance, size: 72, color: Color(0xFF8B3A0F)),
      ),
    );
  }
}

// ── Title block ──────────────────────────────────────────────────────────────
class _TitleBlock extends StatelessWidget {
  const _TitleBlock();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          // Odia script title
          Text(
            'ନିବନ୍ଧକ ସମବାୟ ସମିତି ସମୂହ, ଓଡ଼ିଶା',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFC0390B),
              height: 1.5,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 6),
          // English title
          const Text(
            'The Registrar of Cooperative Societies',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFFC0390B),
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),
          // Sub-title
          Text(
            'Department of Cooperation, Government of Odisha',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF8B3A0F).withOpacity(0.85),
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Animated loading dots ────────────────────────────────────────────────────
class _LoadingDots extends StatefulWidget {
  const _LoadingDots();

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) {
            final delay = i * 0.28;
            final t = ((_ctrl.value - delay) % 1.0 + 1.0) % 1.0;
            final scale =
                0.5 + 0.5 * (1.0 - (t - 0.5).abs() * 2).clamp(0.0, 1.0);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 8 * scale,
              height: 8 * scale,
              decoration: BoxDecoration(
                color: const Color(0xFFC0390B).withOpacity(0.7),
                shape: BoxShape.circle,
              ),
            );
          },
        );
      }),
    );
  }
}
