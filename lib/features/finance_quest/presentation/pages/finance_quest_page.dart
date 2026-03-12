import 'package:flutter/material.dart';

import '../../domain/entities/game_state.dart';
import '../../domain/usecases/finance_game_engine.dart';
import '../controllers/game_controller.dart';
import '../tabs/academy_tab.dart';
import '../tabs/adventure_tab.dart';
import '../tabs/budget_tab.dart';
import '../tabs/rewards_tab.dart';
import '../widgets/summary_header.dart';

class FinanceQuestPage extends StatefulWidget {
  const FinanceQuestPage({
    super.key,
    required this.controller,
  });

  final GameController controller;

  @override
  State<FinanceQuestPage> createState() => _FinanceQuestPageState();
}

class _FinanceQuestPageState extends State<FinanceQuestPage> {
  bool _setupDialogVisible = false;
  int _lastShownLossToken = -1;
  bool _isDayTransitionVisible = false;
  GameState? _previousState;
  _DayTransitionData? _dayTransitionData;

  @override
  void initState() {
    super.initState();
    _previousState = widget.controller.state;
    widget.controller.addListener(_handleControllerUpdate);
  }

  @override
  void didUpdateWidget(covariant FinanceQuestPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleControllerUpdate);
      _previousState = widget.controller.state;
      widget.controller.addListener(_handleControllerUpdate);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerUpdate);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, child) {
        final state = widget.controller.state;
        _handleDialogs(state);

        return Scaffold(
          body: Stack(
            children: [
              IgnorePointer(
                ignoring: _isDayTransitionVisible,
                child: Container(
                  color: const Color(0xFFF7F8FC),
                  child: SafeArea(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.03, 0),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: Stack(
                        key: ValueKey(state.selectedTab),
                        children: [
                          IndexedStack(
                            index: state.selectedTab,
                            children: [
                              _MobileTabScaffold(
                                header: SummaryHeader(state: state),
                                banner: _ActionBanner(
                                  message: widget.controller.lastMessage,
                                  eventType: widget.controller.lastEventType,
                                  token: widget.controller.feedbackToken,
                                ),
                                child: BudgetTab(
                                  controller: widget.controller,
                                  onMessage: _showMessage,
                                ),
                              ),
                              _MobileTabScaffold(
                                header: _TabIntroHeader(
                                  title: 'Остров и экспедиции',
                                  subtitle: 'Экспедиции, карта и побег.',
                                  icon: Icons.explore_rounded,
                                  background: const Color(0xFFEAF4FF),
                                ),
                                banner: _ActionBanner(
                                  message: widget.controller.lastMessage,
                                  eventType: widget.controller.lastEventType,
                                  token: widget.controller.feedbackToken,
                                ),
                                child: AdventureTab(
                                  controller: widget.controller,
                                  onMessage: _showMessage,
                                ),
                              ),
                              _MobileTabScaffold(
                                header: _TabIntroHeader(
                                  title: 'Гуру и вопрос дня',
                                  subtitle: 'Уроки и один вопрос на день.',
                                  icon: Icons.school_rounded,
                                  background: const Color(0xFFF3EEFF),
                                ),
                                banner: _ActionBanner(
                                  message: widget.controller.lastMessage,
                                  eventType: widget.controller.lastEventType,
                                  token: widget.controller.feedbackToken,
                                ),
                                child: AcademyTab(
                                  controller: widget.controller,
                                  onMessage: _showMessage,
                                ),
                              ),
                              _MobileTabScaffold(
                                header: _TabIntroHeader(
                                  title: 'Магазин мерча',
                                  subtitle: 'Мерч и достижения.',
                                  icon: Icons.storefront_rounded,
                                  background: const Color(0xFFFFF5E8),
                                ),
                                banner: _ActionBanner(
                                  message: widget.controller.lastMessage,
                                  eventType: widget.controller.lastEventType,
                                  token: widget.controller.feedbackToken,
                                ),
                                child: RewardsTab(
                                  controller: widget.controller,
                                  onMessage: _showMessage,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (_isDayTransitionVisible && _dayTransitionData != null)
                _DayTransitionOverlay(
                  data: _dayTransitionData!,
                  onContinue: _dismissDayTransition,
                ),
            ],
          ),
          bottomNavigationBar: IgnorePointer(
            ignoring: _isDayTransitionVisible,
            child: NavigationBar(
              selectedIndex: state.selectedTab,
              onDestinationSelected: widget.controller.selectTab,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  selectedIcon: Icon(Icons.account_balance_wallet),
                  label: 'Бюджет',
                ),
                NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore),
                  label: 'Остров',
                ),
                NavigationDestination(
                  icon: Icon(Icons.school_outlined),
                  selectedIcon: Icon(Icons.school),
                  label: 'Гуру',
                ),
                NavigationDestination(
                  icon: Icon(Icons.storefront_outlined),
                  selectedIcon: Icon(Icons.storefront),
                  label: 'Мерч',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _handleControllerUpdate() {
    final previousState = _previousState;
    final currentState = widget.controller.state;

    if (previousState != null &&
        widget.controller.lastEventType == GameEventType.nextDay &&
        currentState.day != previousState.day &&
        mounted) {
      final summary = _DayTransitionData(
        previousDay: previousState.day,
        nextDay: currentState.day,
        healthDelta: currentState.health - previousState.health,
        pointsDelta: currentState.points - previousState.points,
        foodSpent: previousState.foodRations - currentState.foodRations,
        debtText: currentState.hasActiveDebt
            ? '${currentState.debt} монет'
            : '0',
      );
      _playDayTransition(summary);
    }

    _previousState = currentState;
  }

  Future<void> _playDayTransition(_DayTransitionData summary) async {
    setState(() {
      _dayTransitionData = summary;
      _isDayTransitionVisible = true;
    });
  }

  void _dismissDayTransition() {
    if (!mounted) {
      return;
    }
    setState(() {
      _isDayTransitionVisible = false;
      _dayTransitionData = null;
    });
  }

  void _handleDialogs(GameState state) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      if (!state.planLocked && !_setupDialogVisible && !state.finished) {
        _showPreparationDialog();
      }

      if (state.finished &&
          !state.escaped &&
          _lastShownLossToken != widget.controller.feedbackToken) {
        _lastShownLossToken = widget.controller.feedbackToken;
        _showLoseDialog();
      }
    });
  }

  Future<void> _showPreparationDialog() async {
    _setupDialogVisible = true;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, child) {
              final state = widget.controller.state;
              final content = widget.controller.content;
              final essentialsAmount =
                  (content.salary * state.budgetPlan.essentialsPercent / 100).round();
              final lifestyleAmount =
                  (content.salary * state.budgetPlan.lifestylePercent / 100).round();
              final savingsAmount =
                  content.salary - essentialsAmount - lifestyleAmount;

              return AlertDialog(
                backgroundColor: const Color(0xFFFFFFFF),
                title: const Text('Подготовка к месяцу'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F6FA),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text(
                          'Сначала зафиксируйте обязательный план месяца. После старта игры эти параметры уже нельзя менять.',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Обязательные: ${state.budgetPlan.essentialsPercent}% • $essentialsAmount',
                      ),
                      Slider(
                        value: state.budgetPlan.essentialsPercent.toDouble(),
                        min: 35,
                        max: 70,
                        divisions: 35,
                        onChanged: (value) {
                          final essentials = value.round();
                          final lifestyle = state.budgetPlan.lifestylePercent.clamp(
                            10,
                            90 - essentials,
                          );
                          widget.controller.updateBudget(
                            essentialsPercent: essentials,
                            lifestylePercent: lifestyle,
                          );
                        },
                      ),
                      Text(
                        'Образ жизни: ${state.budgetPlan.lifestylePercent}% • $lifestyleAmount',
                      ),
                      Slider(
                        value: state.budgetPlan.lifestylePercent.toDouble(),
                        min: 10,
                        max: (90 - state.budgetPlan.essentialsPercent).toDouble(),
                        divisions: (90 - state.budgetPlan.essentialsPercent - 10),
                        onChanged: (value) {
                          widget.controller.updateBudget(
                            lifestylePercent: value.round(),
                          );
                        },
                      ),
                      Text('Накопления: ${state.budgetPlan.savingsPercent}% • $savingsAmount'),
                      const SizedBox(height: 16),
                      const Text('Фиксированные расходы'),
                      const SizedBox(height: 8),
                      ...content.fixedExpenses.map(
                        (expense) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              Expanded(child: Text(expense.title)),
                              Text('${expense.amount}'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  FilledButton(
                    onPressed: () {
                      widget.controller.confirmBudget();
                      Navigator.of(dialogContext).pop();
                    },
                    child: const Text('Начать игру'),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
    _setupDialogVisible = false;
  }

  Future<void> _showLoseDialog() async {
    final state = widget.controller.state;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFFF3F3),
          title: Row(
            children: [
              const Icon(Icons.error_rounded, color: Color(0xFFD64545)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  state.endingTitle,
                  style: const TextStyle(color: Color(0xFFB3261E)),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(state.endingText),
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () {
                widget.controller.reset();
                Navigator.of(context).pop();
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD64545),
                foregroundColor: Colors.white,
              ),
              child: const Text('Начать заново'),
            ),
          ],
        );
      },
    );
  }
}

class _DayTransitionData {
  const _DayTransitionData({
    required this.previousDay,
    required this.nextDay,
    required this.healthDelta,
    required this.pointsDelta,
    required this.foodSpent,
    required this.debtText,
  });

  final int previousDay;
  final int nextDay;
  final int healthDelta;
  final int pointsDelta;
  final int foodSpent;
  final String debtText;
}

class _DayTransitionOverlay extends StatelessWidget {
  const _DayTransitionOverlay({
    required this.data,
    required this.onContinue,
  });

  final _DayTransitionData data;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.45),
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.92, end: 1),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: Opacity(
                  opacity: value.clamp(0, 1),
                  child: child,
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 28),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'День ${data.previousDay} завершён',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Начинается день ${data.nextDay}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  _DayStatRow(
                    label: 'Еда',
                    value: data.foodSpent > 0 ? '-${data.foodSpent} порц.' : 'без изменений',
                  ),
                  _DayStatRow(
                    label: 'Здоровье',
                    value: _formatDelta(data.healthDelta),
                  ),
                  _DayStatRow(
                    label: 'Баллы',
                    value: _formatDelta(data.pointsDelta),
                  ),
                  _DayStatRow(
                    label: 'Долг',
                    value: data.debtText,
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: onContinue,
                      child: const Text('Продолжить'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDelta(int value) {
    if (value > 0) {
      return '+$value';
    }
    if (value < 0) {
      return '$value';
    }
    return '0';
  }
}

class _DayStatRow extends StatelessWidget {
  const _DayStatRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}

class _MobileTabScaffold extends StatelessWidget {
  const _MobileTabScaffold({
    required this.header,
    required this.banner,
    required this.child,
  });

  final Widget header;
  final Widget banner;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          sliver: SliverToBoxAdapter(child: header),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          sliver: SliverToBoxAdapter(child: banner),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverToBoxAdapter(child: child),
        ),
      ],
    );
  }
}

class _ActionBanner extends StatelessWidget {
  const _ActionBanner({
    required this.message,
    required this.eventType,
    required this.token,
  });

  final String message;
  final GameEventType eventType;
  final int token;

  @override
  Widget build(BuildContext context) {
    if (message.isEmpty) {
      return const SizedBox.shrink();
    }

    final config = switch (eventType) {
      GameEventType.nextDay => (
          icon: Icons.calendar_today_rounded,
          color: const Color(0xFFE8F0FF),
        ),
      GameEventType.damage => (
          icon: Icons.favorite_rounded,
          color: const Color(0xFFFFEEF0),
        ),
      GameEventType.expedition => (
          icon: Icons.hiking_rounded,
          color: const Color(0xFFE8FBF5),
        ),
      GameEventType.food => (
          icon: Icons.lunch_dining_rounded,
          color: const Color(0xFFFFF6E5),
        ),
      GameEventType.lesson => (
          icon: Icons.lightbulb_rounded,
          color: const Color(0xFFF1EDFF),
        ),
      GameEventType.question => (
          icon: Icons.quiz_rounded,
          color: const Color(0xFFEAF1FF),
        ),
      GameEventType.reward => (
          icon: Icons.workspace_premium_rounded,
          color: const Color(0xFFFFF8E8),
        ),
      GameEventType.purchase => (
          icon: Icons.shopping_bag_rounded,
          color: const Color(0xFFEFF7FF),
        ),
      GameEventType.ending => (
          icon: Icons.flag_rounded,
          color: const Color(0xFFFFF0EA),
        ),
      _ => (
          icon: Icons.info_outline_rounded,
          color: const Color(0xFFF4F6FA),
        ),
    };

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, animation) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -0.18),
            end: Offset.zero,
          ).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: Container(
        key: ValueKey(token),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: config.color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(config.icon, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabIntroHeader extends StatelessWidget {
  const _TabIntroHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.background,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 22,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
