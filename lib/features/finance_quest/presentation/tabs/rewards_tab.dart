import 'package:flutter/material.dart';

import '../controllers/game_controller.dart';
import '../widgets/section_card.dart';

class RewardsTab extends StatelessWidget {
  const RewardsTab({
    super.key,
    required this.controller,
    required this.onMessage,
  });

  final GameController controller;
  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    final state = controller.state;
    final content = controller.content;

    return Column(
      children: [
        SectionCard(
          title: 'Магазин мерча компании',
          subtitle: 'Обмен баллов на фирменный мерч.',
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text('Баллы: ${state.points}'),
          ),
          child: Column(
            children: content.rewards.map((reward) {
              final purchased = state.purchasedRewards.contains(reward.id);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFD),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reward.title,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(reward.subtitle),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text('${reward.pointsCost} баллов'),
                          const Spacer(),
                          FilledButton.tonal(
                            onPressed: purchased || state.finished
                                ? null
                                : () => onMessage(controller.buyReward(reward)),
                            child: Text(purchased ? 'Получено' : 'Обменять'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'Достижения',
          subtitle: 'Ваш прогресс.',
          child: state.achievements.isEmpty
              ? const Text(
                  'Пока достижений нет. Экономьте разумно, проходите уроки и закрывайте цели.',
                )
              : Column(
                  children: state.achievements
                      .map(
                        (achievement) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8E8),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(achievement),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }
}
