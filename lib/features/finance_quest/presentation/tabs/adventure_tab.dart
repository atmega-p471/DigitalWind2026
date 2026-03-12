import 'package:flutter/material.dart';

import '../../domain/entities/game_content.dart';
import '../../domain/entities/game_state.dart';
import '../controllers/game_controller.dart';
import '../widgets/section_card.dart';

class AdventureTab extends StatelessWidget {
  const AdventureTab({
    super.key,
    required this.controller,
    required this.onMessage,
  });

  final GameController controller;
  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    final state = controller.state;

    return Column(
      children: [
        SectionCard(
          title: 'Остров и побег',
          subtitle: 'Остров даёт ресурсы и путь к победе. Не сбежали за 30 дней — поражение.',
          child: Column(
            children: [
              _ProgressCard(state: state),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed:
                      state.finished ? null : () => onMessage(controller.attemptEscape()),
                  child: const Text('Попробовать покинуть остров'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...[
          (
            title: 'Пляж',
            subtitle: 'Безопасный способ найти немного монет экспедиции.',
            location: AdventureLocation.beach,
          ),
          (
            title: 'Лес',
            subtitle: 'Материалы для плота. С топором польза заметно выше.',
            location: AdventureLocation.forest,
          ),
          (
            title: 'Пещера',
            subtitle: 'Крупная награда, но без карты и опыта очень опасно.',
            location: AdventureLocation.cave,
          ),
        ].map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SectionCard(
              title: item.title,
              subtitle: item.subtitle,
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.tonal(
                  onPressed: state.finished
                      ? null
                      : () => onMessage(controller.explore(item.location)),
                  child: Text(
                    state.expeditionTakenToday
                        ? 'На сегодня экспедиция уже была'
                        : 'Отправиться в экспедицию',
                  ),
                ),
              ),
            ),
          ),
        ),
        SectionCard(
          title: 'Снаряжение и рынок',
          subtitle: 'Покупки и долги.',
          child: Column(
            children: [
              _EquipmentTile(
                title: 'Топор',
                subtitle: '160 монет • ускоряет сбор материалов',
                purchased: state.hasAxe,
                onPressed: () => onMessage(
                  controller.buyEquipment(
                    equipmentId: 'axe',
                    title: 'Топор',
                    cost: 160,
                  ),
                ),
              ),
              _EquipmentTile(
                title: 'Палатка',
                subtitle: '140 монет • снижает урон от голода',
                purchased: state.hasTent,
                onPressed: () => onMessage(
                  controller.buyEquipment(
                    equipmentId: 'tent',
                    title: 'Палатка',
                    cost: 140,
                  ),
                ),
              ),
              _EquipmentTile(
                title: 'Карта острова',
                subtitle: '120 монет • нужна для безопасной пещеры и побега',
                purchased: state.hasMap,
                onPressed: () => onMessage(
                  controller.buyEquipment(
                    equipmentId: 'map',
                    title: 'Карта острова',
                    cost: 120,
                  ),
                ),
              ),
              _EquipmentTile(
                title: 'Дешёвый плот',
                subtitle: '190 монет • быстрый, но опасный вариант',
                purchased: state.hasCheapRaft,
                onPressed: () => onMessage(
                  controller.buyEquipment(
                    equipmentId: 'cheap_raft',
                    title: 'Дешёвый плот',
                    cost: 190,
                  ),
                ),
              ),
              _EquipmentTile(
                title: 'Надёжный плот',
                subtitle: '320 монет • лучший шанс на спасение',
                purchased: state.hasStrongRaft,
                onPressed: () => onMessage(
                  controller.buyEquipment(
                    equipmentId: 'strong_raft',
                    title: 'Надёжный плот',
                    cost: 320,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF2EC),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFFD8C9)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Долг',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      state.hasActiveDebt
                          ? 'К возврату: ${state.debt} монет'
                          : 'Сумма займа: ${state.loanRequestedAmount} монет',
                    ),
                    const SizedBox(height: 4),
                    Text(
                      state.hasActiveDebt
                          ? (state.loanGraceDaysLeft > 0
                              ? 'Сейчас долг без процентов. Через ${state.loanGraceDaysLeft} дн. начнётся 5% в день.'
                              : 'На текущий долг уже начисляется 5% в день.')
                          : 'Условия: 3 дня без процентов, затем 5% в день. Вернуть нужно весь текущий долг целиком.',
                    ),
                    Slider(
                      value: state.loanRequestedAmount.toDouble(),
                      min: 10,
                      max: 500,
                      divisions: 49,
                      label: '${state.loanRequestedAmount}',
                      onChanged: state.finished || state.hasActiveDebt
                          ? null
                          : (value) => controller.updateLoanRequestAmount(
                                value.round(),
                              ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: state.finished
                                ? null
                                : () => onMessage(controller.takeLoan()),
                            child: const Text('Взять долг'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: state.finished || state.debt == 0
                                ? null
                                : () => onMessage(controller.repayLoan()),
                            child: Text('Вернуть ${state.debt}'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final tags = [
      state.hasAxe ? 'Топор есть' : 'Топора нет',
      state.hasTent ? 'Палатка есть' : 'Палатки нет',
      state.hasMap ? 'Карта куплена' : 'Карта не куплена',
      state.debt > 0 ? 'Долг: ${state.debt}' : 'Без долгов',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Прогресс плота: ${state.raftProgress}/100'),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: 0,
              end: (state.raftProgress / 100).clamp(0.0, 1.0),
            ),
            duration: const Duration(milliseconds: 350),
            builder: (context, value, child) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 10,
                borderRadius: BorderRadius.circular(99),
              );
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: tags
                .map(
                  (tag) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(tag),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _EquipmentTile extends StatelessWidget {
  const _EquipmentTile({
    required this.title,
    required this.subtitle,
    required this.purchased,
    required this.onPressed,
  });

  final String title;
  final String subtitle;
  final bool purchased;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFD),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(subtitle),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonal(
                onPressed: purchased ? null : onPressed,
                child: Text(purchased ? 'Уже куплено' : 'Купить'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
