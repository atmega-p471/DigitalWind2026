import 'package:flutter/material.dart';

enum TabSceneType { budget, island, guru, merch }

class TabSceneBanner extends StatelessWidget {
  const TabSceneBanner({
    super.key,
    required this.type,
    required this.title,
    required this.subtitle,
  });

  final TabSceneType type;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _colorsForType(type),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF121826),
                ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF394150),
                ),
          ),
          const SizedBox(height: 16),
          AspectRatio(
            aspectRatio: 2.2,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.38),
                borderRadius: BorderRadius.circular(24),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  children: [
                    Positioned.fill(child: _backgroundForType(type)),
                    Positioned.fill(child: _sceneForType(type)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _colorsForType(TabSceneType type) {
    switch (type) {
      case TabSceneType.budget:
        return const [Color(0xFFEAF2FF), Color(0xFFDFF7F3)];
      case TabSceneType.island:
        return const [Color(0xFFE3F4FF), Color(0xFFD7F8E8)];
      case TabSceneType.guru:
        return const [Color(0xFFF8EDFF), Color(0xFFFFF2E2)];
      case TabSceneType.merch:
        return const [Color(0xFFFFF3E8), Color(0xFFFFF9DB)];
    }
  }

  Widget _backgroundForType(TabSceneType type) {
    switch (type) {
      case TabSceneType.budget:
        return const _BudgetBackdrop();
      case TabSceneType.island:
        return const _IslandBackdrop();
      case TabSceneType.guru:
        return const _GuruBackdrop();
      case TabSceneType.merch:
        return const _MerchBackdrop();
    }
  }

  Widget _sceneForType(TabSceneType type) {
    switch (type) {
      case TabSceneType.budget:
        return const _BudgetScene();
      case TabSceneType.island:
        return const _IslandScene();
      case TabSceneType.guru:
        return const _GuruScene();
      case TabSceneType.merch:
        return const _MerchScene();
    }
  }
}

class _BudgetBackdrop extends StatelessWidget {
  const _BudgetBackdrop();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(color: const Color(0xFFF4F8FF)),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 46,
          child: Container(color: const Color(0xFFD8C8B8)),
        ),
        Positioned(
          left: 18,
          top: 18,
          child: Container(
            width: 44,
            height: 30,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}

class _BudgetScene extends StatelessWidget {
  const _BudgetScene();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: 22,
          right: 22,
          bottom: 30,
          child: Container(
            height: 16,
            decoration: BoxDecoration(
              color: const Color(0xFFB98A62),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        Positioned(
          left: 48,
          bottom: 46,
          child: _PersonFigure(
            shirt: const Color(0xFF4C6FFF),
            skin: const Color(0xFFF4C7A1),
          ),
        ),
        Positioned(
          left: 104,
          bottom: 52,
          child: Container(
            width: 56,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF1F2937),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        Positioned(
          right: 36,
          bottom: 50,
          child: Container(
            width: 36,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0B3),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.lightbulb_rounded, color: Color(0xFFE0A800)),
          ),
        ),
        Positioned(
          right: 78,
          bottom: 54,
          child: Container(
            width: 28,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFBEE3F8),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
    );
  }
}

class _IslandBackdrop extends StatelessWidget {
  const _IslandBackdrop();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(color: const Color(0xFF9FE7FF)),
        ),
        Positioned(
          left: -10,
          top: 14,
          child: Container(
            width: 80,
            height: 26,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ),
        Positioned(
          right: 10,
          top: 24,
          child: Container(
            width: 56,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ),
      ],
    );
  }
}

class _IslandScene extends StatelessWidget {
  const _IslandScene();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: 44,
          right: 44,
          top: 22,
          bottom: 22,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF6D47A),
              borderRadius: BorderRadius.circular(80),
            ),
          ),
        ),
        Positioned(
          left: 72,
          top: 38,
          child: Container(
            width: 70,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF52B788),
              borderRadius: BorderRadius.circular(40),
            ),
          ),
        ),
        Positioned(
          left: 58,
          top: 24,
          child: _PalmTree(),
        ),
        Positioned(
          right: 62,
          bottom: 32,
          child: _PalmTree(),
        ),
        Positioned(
          right: 28,
          bottom: 30,
          child: Container(
            width: 42,
            height: 20,
            decoration: BoxDecoration(
              color: const Color(0xFF8D6E63),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.sailing_rounded, size: 14, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _GuruBackdrop extends StatelessWidget {
  const _GuruBackdrop();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(color: const Color(0xFFFFF7EC)),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 44,
          child: Container(color: const Color(0xFFE5C9A1)),
        ),
      ],
    );
  }
}

class _GuruScene extends StatelessWidget {
  const _GuruScene();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: 18,
          right: 18,
          bottom: 28,
          child: Container(
            height: 72,
            decoration: BoxDecoration(
              color: const Color(0xFFE2B887),
              borderRadius: BorderRadius.circular(28),
            ),
          ),
        ),
        Positioned(
          left: 44,
          right: 44,
          top: 18,
          child: Container(
            height: 74,
            decoration: BoxDecoration(
              color: const Color(0xFFD49A5A),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(80),
                topRight: Radius.circular(80),
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
          ),
        ),
        Positioned(
          left: 86,
          bottom: 38,
          child: _PersonFigure(
            shirt: const Color(0xFF8E44AD),
            skin: const Color(0xFFF1C6A8),
          ),
        ),
        Positioned(
          right: 58,
          bottom: 42,
          child: Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              color: Color(0xFFFFD166),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome_rounded, size: 18, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _MerchBackdrop extends StatelessWidget {
  const _MerchBackdrop();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(color: const Color(0xFFFFFBF3)),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 44,
          child: Container(color: const Color(0xFFF1DFC8)),
        ),
      ],
    );
  }
}

class _MerchScene extends StatelessWidget {
  const _MerchScene();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: 24,
          right: 24,
          top: 34,
          child: Container(
            height: 10,
            decoration: BoxDecoration(
              color: const Color(0xFFC59B6D),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: 34,
          child: Container(
            height: 10,
            decoration: BoxDecoration(
              color: const Color(0xFFC59B6D),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        Positioned(
          left: 34,
          top: 10,
          child: Container(
            width: 46,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFF7C4DFF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.checkroom_rounded, color: Colors.white),
          ),
        ),
        Positioned(
          left: 96,
          top: 16,
          child: Container(
            width: 28,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF4DABF7),
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        Positioned(
          right: 34,
          top: 18,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFFFD166),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.auto_awesome, color: Colors.white),
          ),
        ),
        Positioned(
          left: 46,
          bottom: 6,
          child: Container(
            width: 40,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFF3A7BFF),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.workspace_premium_rounded, color: Colors.white),
          ),
        ),
        Positioned(
          right: 48,
          bottom: 8,
          child: Container(
            width: 54,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFFFA94D),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.redeem_rounded, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _PalmTree extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 48,
      child: Stack(
        children: [
          Positioned(
            left: 15,
            top: 16,
            child: Container(
              width: 4,
              height: 26,
              decoration: BoxDecoration(
                color: const Color(0xFF8D6E63),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            child: Icon(Icons.park_rounded, size: 34, color: const Color(0xFF2F9E44)),
          ),
        ],
      ),
    );
  }
}

class _PersonFigure extends StatelessWidget {
  const _PersonFigure({
    required this.shirt,
    required this.skin,
  });

  final Color shirt;
  final Color skin;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 62,
      child: Stack(
        children: [
          Positioned(
            left: 10,
            top: 0,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: skin,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: 6,
            top: 18,
            child: Container(
              width: 28,
              height: 26,
              decoration: BoxDecoration(
                color: shirt,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          Positioned(
            left: 12,
            bottom: 0,
            child: Container(
              width: 4,
              height: 18,
              color: const Color(0xFF4A5568),
            ),
          ),
          Positioned(
            right: 12,
            bottom: 0,
            child: Container(
              width: 4,
              height: 18,
              color: const Color(0xFF4A5568),
            ),
          ),
        ],
      ),
    );
  }
}
