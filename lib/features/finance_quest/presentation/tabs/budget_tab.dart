import 'package:flutter/material.dart';

import '../../domain/entities/game_content.dart';
import '../../domain/entities/game_state.dart';
import '../controllers/game_controller.dart';
import '../widgets/section_card.dart';

class BudgetTab extends StatelessWidget {
  const BudgetTab({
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
        if (state.finished) ...[
          _EndingBanner(state: state, onReset: controller.reset),
          const SizedBox(height: 12),
        ],
        SectionCard(
          title: 'План месяца',
          subtitle: state.planLocked
              ? 'План зафиксирован на старте месяца.'
              : 'Распределите зарплату по категориям.',
          child: state.planLocked
              ? _BudgetSummary(state: state, content: content)
              : _BudgetPlanner(
                  state: state,
                  content: content,
                  onBudgetChanged: controller.updateBudget,
                  onConfirm: () => onMessage(controller.confirmBudget()),
                ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'Еда и базовые расходы',
          subtitle: 'Запас еды и обязательные траты.',
          child: Column(
            children: [
              ...content.fixedExpenses.map(
                (expense) => _ExpenseRow(expense: expense),
              ),
              const SizedBox(height: 12),
              _FoodStatusCard(
                state: state,
                content: content,
                onRestock:
                    state.finished ? null : () => onMessage(controller.restockFood()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'Конверты и найденные монеты',
          subtitle: 'Остатки бюджета и монеты экспедиции.',
          child: Column(
            children: [
              _BudgetMeter(
                title: 'Обязательные',
                value: state.essentialsLeft,
                total: content.salary,
                color: const Color(0xFF3A7BFF),
              ),
              _BudgetMeter(
                title: 'Образ жизни',
                value: state.lifestyleLeft,
                total: content.salary,
                color: const Color(0xFFFFA94D),
              ),
              _BudgetMeter(
                title: 'Накопления',
                value: state.savingsLeft,
                total: content.salary,
                color: const Color(0xFF12B886),
              ),
              _BudgetMeter(
                title: 'Монеты экспедиции',
                value: state.cashFound,
                total: content.salary,
                color: const Color(0xFF845EF7),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'Финансовые цели',
          subtitle: 'Три цели на месяц. Ноль закрытых целей снижает итоговую оценку.',
          child: Column(
            children: [
              ...content.goals.map(
                (goal) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _GoalTile(
                    title: goal.title,
                    progress: state.goalProgress[goal.id] ?? 0,
                    target: goal.targetAmount,
                    onSave: state.finished
                        ? null
                        : () => onMessage(controller.saveToGoal(goal)),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (state.hasActiveDebt) ...[
          const SizedBox(height: 12),
          SectionCard(
            title: 'Статус долга',
            subtitle: state.loanGraceDaysLeft > 0
                ? 'До процентов осталось ${state.loanGraceDaysLeft} дн.'
                : 'На долг начисляется 5% в день.',
            child: _LoanStatusCard(state: state),
          ),
        ],
        const SizedBox(height: 12),
        SectionCard(
          title: 'Ход месяца',
          subtitle: 'Переход к следующему дню.',
          child: LayoutBuilder(
            builder: (context, constraints) {
              final useColumn = constraints.maxWidth < 360;

              final nextDayButton = SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed:
                      state.finished ? null : () => onMessage(controller.advanceDay()),
                  icon: const Icon(Icons.skip_next_rounded),
                  label: const Text('Следующий день'),
                ),
              );

              final resetButton = SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: controller.reset,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE25555),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Начать заново'),
                ),
              );

              if (useColumn) {
                return Column(
                  children: [
                    nextDayButton,
                    const SizedBox(height: 10),
                    resetButton,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: nextDayButton),
                  const SizedBox(width: 12),
                  Expanded(child: resetButton),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BudgetSummary extends StatelessWidget {
  const _BudgetSummary({
    required this.state,
    required this.content,
  });

  final GameState state;
  final GameContent content;

  @override
  Widget build(BuildContext context) {
    final essentialsAmount =
        (content.salary * state.budgetPlan.essentialsPercent / 100).round();
    final lifestyleAmount =
        (content.salary * state.budgetPlan.lifestylePercent / 100).round();
    final savingsAmount = content.salary - essentialsAmount - lifestyleAmount;

    return Column(
      children: [
        _SummaryPill('Обязательные', '$essentialsAmount'),
        const SizedBox(height: 10),
        _SummaryPill('Образ жизни', '$lifestyleAmount'),
        const SizedBox(height: 10),
        _SummaryPill('Накопления', '$savingsAmount'),
      ],
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill(this.title, this.value);

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5FA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Text(value, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    );
  }
}

class _BudgetPlanner extends StatelessWidget {
  const _BudgetPlanner({
    required this.state,
    required this.content,
    required this.onBudgetChanged,
    required this.onConfirm,
  });

  final GameState state;
  final GameContent content;
  final void Function({
    int? essentialsPercent,
    int? lifestylePercent,
  }) onBudgetChanged;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final essentialsAmount =
        (content.salary * state.budgetPlan.essentialsPercent / 100).round();
    final lifestyleAmount =
        (content.salary * state.budgetPlan.lifestylePercent / 100).round();
    final savingsAmount = content.salary - essentialsAmount - lifestyleAmount;

    return Column(
      children: [
        _SliderBlock(
          title: 'Обязательные расходы',
          subtitle:
              '${state.budgetPlan.essentialsPercent}% • $essentialsAmount монет',
          value: state.budgetPlan.essentialsPercent.toDouble(),
          min: 35,
          max: 70,
          enabled: !state.planLocked && !state.finished,
          onChanged: (value) {
            final essentials = value.round();
            final lifestyle = state.budgetPlan.lifestylePercent.clamp(
              10,
              90 - essentials,
            );
            onBudgetChanged(
              essentialsPercent: essentials,
              lifestylePercent: lifestyle,
            );
          },
        ),
        _SliderBlock(
          title: 'Образ жизни',
          subtitle:
              '${state.budgetPlan.lifestylePercent}% • $lifestyleAmount монет',
          value: state.budgetPlan.lifestylePercent.toDouble(),
          min: 10,
          max: (90 - state.budgetPlan.essentialsPercent).toDouble(),
          enabled: !state.planLocked && !state.finished,
          onChanged: (value) {
            onBudgetChanged(lifestylePercent: value.round());
          },
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF6F8FD),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            'Накопления: ${state.budgetPlan.savingsPercent}% • $savingsAmount монет',
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: state.planLocked || state.finished ? null : onConfirm,
            child: Text(
              state.planLocked ? 'Бюджет уже утверждён' : 'Утвердить бюджет',
            ),
          ),
        ),
      ],
    );
  }
}

class _FoodStatusCard extends StatelessWidget {
  const _FoodStatusCard({
    required this.state,
    required this.content,
    required this.onRestock,
  });

  final GameState state;
  final GameContent content;
  final VoidCallback? onRestock;

  @override
  Widget build(BuildContext context) {
    final restockCost = content.dailyFoodCost * content.foodRestockPack;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Запас еды: ${state.foodRations} порций'),
          const SizedBox(height: 6),
          Text(
            'Каждый день тратится 1 порция. Пополнение: ${content.foodRestockPack} порций за $restockCost монет.',
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonal(
              onPressed: onRestock,
              child: const Text('Пополнить запас еды'),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoanStatusCard extends StatelessWidget {
  const _LoanStatusCard({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6F1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Текущий долг: ${state.debt} монет'),
          const SizedBox(height: 6),
          Text(
            state.loanGraceDaysLeft > 0
                ? 'Возврат сейчас: ${state.debt} монет. Проценты 5% в день начнутся через ${state.loanGraceDaysLeft} дн.'
                : 'Возврат сейчас: ${state.debt} монет. На долг уже начисляется 5% в день.',
          ),
        ],
      ),
    );
  }
}

class _SliderBlock extends StatelessWidget {
  const _SliderBlock({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.min,
    required this.max,
    required this.enabled,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final double value;
  final double min;
  final double max;
  final bool enabled;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final effectiveMax = max < min ? min : max;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
          Slider(
            value: value.clamp(min, effectiveMax),
            min: min,
            max: effectiveMax,
            divisions: (effectiveMax - min).round(),
            onChanged: enabled ? onChanged : null,
          ),
        ],
      ),
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({required this.expense});

  final FixedExpense expense;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(child: Text(expense.title)),
          Text('${expense.amount}'),
        ],
      ),
    );
  }
}

class _BudgetMeter extends StatelessWidget {
  const _BudgetMeter({
    required this.title,
    required this.value,
    required this.total,
    required this.color,
  });

  final String title;
  final int value;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final safeValue = value < 0 ? 0 : value;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title)),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text('$value', key: ValueKey('$title-$value')),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: 0,
              end: (safeValue / total).clamp(0.0, 1.0),
            ),
            duration: const Duration(milliseconds: 350),
            builder: (context, animatedValue, child) {
              return LinearProgressIndicator(
                value: animatedValue,
                minHeight: 9,
                borderRadius: BorderRadius.circular(99),
                color: color,
                backgroundColor: color.withValues(alpha: 0.12),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({
    required this.title,
    required this.progress,
    required this.target,
    required this.onSave,
  });

  final String title;
  final int progress;
  final int target;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFD),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title)),
              Text('$progress / $target'),
            ],
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: 0,
              end: (progress / target).clamp(0.0, 1.0),
            ),
            duration: const Duration(milliseconds: 350),
            builder: (context, value, child) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 8,
                borderRadius: BorderRadius.circular(99),
              );
            },
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonal(
              onPressed: onSave,
              child: const Text('Отложить 60 монет'),
            ),
          ),
        ],
      ),
    );
  }
}

class _EndingBanner extends StatelessWidget {
  const _EndingBanner({
    required this.state,
    required this.onReset,
  });

  final GameState state;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: state.escaped ? const Color(0xFFE9F7F1) : const Color(0xFFFFF0F0),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(state.endingTitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(state.endingText),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onReset,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE25555),
              foregroundColor: Colors.white,
            ),
            child: const Text('Начать заново'),
          ),
        ],
      ),
    );
  }
}
