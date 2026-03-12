import 'package:flutter/material.dart';

import '../../domain/entities/game_state.dart';

class SummaryHeader extends StatelessWidget {
  const SummaryHeader({
    super.key,
    required this.state,
  });

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final stats = [
      _HeaderStat(
        title: 'День',
        value: '${state.day}/30',
        color: const Color(0xFFE8F0FF),
      ),
      _HeaderStat(
        title: 'Здоровье',
        value: '${state.health}',
        color: const Color(0xFFFFEEF0),
      ),
      _HeaderStat(
        title: 'Еда',
        value: '${state.foodRations}',
        color: const Color(0xFFFFF6E5),
      ),
      _HeaderStat(
        title: 'Доступно',
        value: '${state.liquidity}',
        color: const Color(0xFFE8FBF5),
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Финансовый квест',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontSize: 26,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Бюджет месяца и выживание на острове',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 360;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: stats.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: compact ? 1.55 : 1.8,
                  ),
                  itemBuilder: (context, index) {
                    final stat = stats[index];
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: EdgeInsets.all(compact ? 12 : 14),
                      decoration: BoxDecoration(
                        color: stat.color,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            stat.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontSize: compact ? 13 : 14,
                                ),
                          ),
                          SizedBox(height: compact ? 4 : 6),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              stat.value,
                              key: ValueKey('${stat.title}-${stat.value}'),
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontSize: compact ? 20 : 22,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 360;
                final children = [
                  _InfoTile(
                    title: 'Интуиция',
                    value: state.intuitionLabel,
                    background: const Color(0xFFF1F3FA),
                  ),
                  _InfoTile(
                    title: 'Кредит',
                    value: state.creditLabel,
                    background: const Color(0xFFF1F3FA),
                  ),
                  if (state.hasActiveDebt)
                    _InfoTile(
                      title: 'Долг',
                      value: state.loanGraceDaysLeft > 0
                          ? '${state.debt} • 5% через ${state.loanGraceDaysLeft} дн.'
                          : '${state.debt} • 5%/день',
                      background: const Color(0xFFFFF0EA),
                    ),
                ];

                if (compact) {
                  return Column(
                    children: children
                        .map(
                          (child) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: child,
                          ),
                        )
                        .toList(),
                  );
                }

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: children[0]),
                        const SizedBox(width: 8),
                        Expanded(child: children[1]),
                      ],
                    ),
                    if (children.length > 2) ...[
                      const SizedBox(height: 8),
                      children[2],
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderStat {
  const _HeaderStat({
    required this.title,
    required this.value,
    required this.color,
  });

  final String title;
  final String value;
  final Color color;
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.title,
    required this.value,
    required this.background,
  });

  final String title;
  final String value;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}
