import 'dart:math' as math;

import '../entities/game_content.dart';
import '../entities/game_state.dart';

enum GameEventType {
  info,
  nextDay,
  damage,
  expedition,
  lesson,
  question,
  purchase,
  food,
  reward,
  ending,
}

class GameActionResult {
  const GameActionResult({
    required this.state,
    required this.message,
    this.eventType = GameEventType.info,
  });

  final GameState state;
  final String message;
  final GameEventType eventType;
}

class FinanceGameEngine {
  static const int _loanGraceDays = 3;
  static const double _loanDailyInterestRate = 0.05;

  GameState createInitialState(GameContent content) {
    return GameState(
      day: 1,
      health: 100,
      points: 0,
      intuition: 0,
      creditScore: 72,
      debt: 0,
      loanGraceDaysLeft: 0,
      loanRequestedAmount: 200,
      raftProgress: 0,
      cashFound: 0,
      foodRations: 0,
      essentialsLeft: 0,
      lifestyleLeft: 0,
      savingsLeft: 0,
      planLocked: false,
      expeditionTakenToday: false,
      hasAxe: false,
      hasTent: false,
      hasMap: false,
      hasCheapRaft: false,
      hasStrongRaft: false,
      finished: false,
      escaped: false,
      endingTitle: '',
      endingText: '',
      selectedTab: 0,
      budgetPlan: const BudgetPlan(
        essentialsPercent: 50,
        lifestylePercent: 30,
      ),
      goalProgress: {
        for (final goal in content.goals) goal.id: 0,
      },
      completedLessons: <String>{},
      completedQuizzes: <String>{},
      purchasedRewards: <String>{},
      achievements: <String>{},
      journal: const [
        JournalEntry(
          day: 1,
          text:
              'Новый месяц начался. Сначала распределите зарплату, затем следите за запасом еды, вопросом дня и расходами.',
        ),
      ],
    );
  }

  GameState updateTab(GameState state, int tabIndex) {
    return state.copyWith(selectedTab: tabIndex);
  }

  GameState updateBudgetPlan(
    GameState state, {
    int? essentialsPercent,
    int? lifestylePercent,
  }) {
    final updatedPlan = state.budgetPlan.copyWith(
      essentialsPercent: essentialsPercent,
      lifestylePercent: lifestylePercent,
    );
    return state.copyWith(budgetPlan: updatedPlan);
  }

  GameState updateLoanRequestAmount(GameState state, int amount) {
    return state.copyWith(
      loanRequestedAmount: amount.clamp(10, 500),
    );
  }

  GameActionResult confirmBudget(GameState state, GameContent content) {
    if (state.planLocked) {
      return GameActionResult(
        state: state,
        message: 'Бюджет уже зафиксирован.',
      );
    }

    final essentials = (content.salary * state.budgetPlan.essentialsPercent / 100)
        .round();
    final lifestyle = (content.salary * state.budgetPlan.lifestylePercent / 100)
        .round();
    final savings = content.salary - essentials - lifestyle;
    final fixedTotal =
        content.fixedExpenses.fold<int>(0, (sum, item) => sum + item.amount);
    final initialFood = _initialFoodStock(content);

    var nextState = state.copyWith(
      essentialsLeft: essentials - fixedTotal,
      lifestyleLeft: lifestyle,
      savingsLeft: savings,
      foodRations: initialFood,
      planLocked: true,
      points: state.points + 10,
    );
    nextState = _appendJournal(
      nextState,
      'Бюджет утверждён. На старте куплено $initialFood порций еды.',
    );

    if (nextState.essentialsLeft < 0) {
      nextState = nextState.copyWith(
        health: _clamp(nextState.health - 10, 0, 100),
        creditScore: _clamp(nextState.creditScore - 8, 0, 100),
      );
      nextState = _appendJournal(
        nextState,
        'Обязательные расходы недофинансированы, поэтому старт месяца уже рискованный.',
      );
    }

    return GameActionResult(
      state: _refreshAchievements(nextState, content),
      message: 'Подготовка завершена. Месяц начался.',
      eventType: GameEventType.info,
    );
  }

  GameActionResult restockFood(GameState state, GameContent content) {
    if (!state.planLocked) {
      return GameActionResult(
        state: state,
        message: 'Сначала утвердите бюджет.',
      );
    }
    if (state.finished) {
      return GameActionResult(state: state, message: 'Игра уже завершена.');
    }

    final rationCount = content.foodRestockPack;
    final cost = rationCount * content.dailyFoodCost;
    final charge = _charge(
      state: state,
      amount: cost,
      bucket: BudgetBucket.essentials,
      label: 'Пополнение еды',
    );
    if (!charge.success) {
      return GameActionResult(
        state: state,
        message: charge.message,
        eventType: GameEventType.info,
      );
    }

    var nextState = charge.state.copyWith(
      foodRations: charge.state.foodRations + rationCount,
      points: charge.state.points + 4,
    );
    nextState = _appendJournal(
      nextState,
      'Куплено $rationCount новых порций еды за $cost монет.',
    );

    return GameActionResult(
      state: nextState,
      message: 'Еда пополнена: +$rationCount порций.',
      eventType: GameEventType.food,
    );
  }

  GameActionResult advanceDay(GameState state, GameContent content) {
    if (!state.planLocked) {
      return GameActionResult(
        state: state,
        message: 'Сначала утвердите бюджет месяца.',
      );
    }
    if (state.finished) {
      return GameActionResult(state: state, message: 'Игра уже завершена.');
    }

    var nextState = state;

    if (nextState.foodRations > 0) {
      nextState = nextState.copyWith(
        foodRations: nextState.foodRations - 1,
        health: _clamp(nextState.health + 1, 0, 100),
        points: nextState.points + 4,
      );
      nextState = _appendJournal(
        nextState,
        'Потрачена 1 порция еды. Остаток: ${nextState.foodRations}.',
      );
    } else {
      final damage = nextState.hasTent ? 8 : 14;
      nextState = nextState.copyWith(
        points: math.max(0, nextState.points - 4),
        health: _clamp(nextState.health - damage, 0, 100),
      );
      nextState = _appendJournal(
        nextState,
        'Еда закончилась. Здоровье снизилось на $damage.',
      );
    }

    if (nextState.day % 7 == 0) {
      final surpriseCharge = _charge(
        state: nextState,
        amount: 25,
        bucket: BudgetBucket.essentials,
        label: 'Незапланированные коммунальные расходы',
      );
      nextState = surpriseCharge.state;
      if (!surpriseCharge.success) {
        nextState = nextState.copyWith(
          health: _clamp(nextState.health - 5, 0, 100),
          creditScore: _clamp(nextState.creditScore - 4, 0, 100),
        );
        nextState = _appendJournal(
          nextState,
          'Шторм увеличил обязательные расходы, а резерв не выдержал.',
        );
      }
    }

    if (nextState.debt > 0) {
      if (nextState.loanGraceDaysLeft > 0) {
        nextState = nextState.copyWith(
          loanGraceDaysLeft: nextState.loanGraceDaysLeft - 1,
          creditScore: _clamp(nextState.creditScore - 1, 0, 100),
        );
        nextState = _appendJournal(
          nextState,
          'До процентов по долгу осталось ${nextState.loanGraceDaysLeft} дн.',
        );
      } else {
        final interest = math.max(1, (nextState.debt * _loanDailyInterestRate).round());
        nextState = nextState.copyWith(
          debt: nextState.debt + interest,
          creditScore: _clamp(nextState.creditScore - 2, 0, 100),
        );
        nextState = _appendJournal(
          nextState,
          'На долг начислен процент: +$interest монет.',
        );
      }
    }

    if (nextState.health <= 0) {
      return GameActionResult(
        state: _finishGame(
          nextState,
          content,
          escaped: false,
          title: 'Запасы закончились',
          text:
              'Игнорирование базовых расходов подорвало безопасность. Месяц завершился поражением.',
        ),
        message: 'Вы не смогли дотянуть до конца месяца.',
        eventType: GameEventType.ending,
      );
    }

    if (nextState.day >= 30) {
      return GameActionResult(
        state: _finishGame(
          nextState,
          content,
          escaped: false,
          title: '30 дней прошли, но вы не выбрались',
          text:
              'Вы прожили месяц, но не успели покинуть остров. Это считается поражением, потому что главная цель экспедиции не выполнена.',
        ),
        message: '30 дней истекли. Побег не состоялся.',
        eventType: GameEventType.ending,
      );
    }

    nextState = nextState.copyWith(
      day: nextState.day + 1,
      expeditionTakenToday: false,
    );

    return GameActionResult(
      state: _refreshAchievements(nextState, content),
      message: 'Начался день ${nextState.day}. Открыт новый вопрос дня.',
      eventType: GameEventType.nextDay,
    );
  }

  GameActionResult explore(
    GameState state,
    GameContent content,
    AdventureLocation location,
  ) {
    final validation = _validateExploration(state);
    if (validation != null) {
      return GameActionResult(state: state, message: validation);
    }

    var nextState = state.copyWith(expeditionTakenToday: true);
    var message = 'Экспедиция завершена.';
    var eventType = GameEventType.expedition;

    switch (location) {
      case AdventureLocation.beach:
        final reward = 55 + (nextState.intuition * 12);
        nextState = nextState.copyWith(
          cashFound: nextState.cashFound + reward,
          points: nextState.points + 12,
        );
        nextState = _appendJournal(
          nextState,
          'На пляже найден сундук с $reward монетами.',
        );
        message = 'Пляж принёс +$reward найденных монет.';
      case AdventureLocation.forest:
        if (nextState.hasAxe) {
          final reward = 35 + (nextState.intuition * 6);
          nextState = nextState.copyWith(
            cashFound: nextState.cashFound + reward,
            raftProgress: _clamp(nextState.raftProgress + 18, 0, 100),
            points: nextState.points + 16,
          );
          nextState = _appendJournal(
            nextState,
            'С топором вы собрали материалы и заработали $reward монет.',
          );
          message = 'Лес дал материалы и +$reward монет.';
        } else {
          nextState = nextState.copyWith(
            cashFound: nextState.cashFound + 12,
            raftProgress: _clamp(nextState.raftProgress + 6, 0, 100),
            points: nextState.points + 4,
            health: _clamp(nextState.health - 7, 0, 100),
          );
          nextState = _appendJournal(
            nextState,
            'Без топора экспедиция оказалась изнурительной и малоэффективной.',
          );
          message = 'Без топора лес нанёс урон и дал мало ресурсов.';
          eventType = GameEventType.damage;
        }
      case AdventureLocation.cave:
        if (nextState.hasMap || nextState.intuition >= 2) {
          final reward = 110 + (nextState.intuition * 15);
          nextState = nextState.copyWith(
            cashFound: nextState.cashFound + reward,
            raftProgress: _clamp(nextState.raftProgress + 10, 0, 100),
            points: nextState.points + 22,
          );
          nextState = _appendJournal(
            nextState,
            'Пещера принесла крупную добычу на $reward монет.',
          );
          message = 'Пещера принесла +$reward монет.';
        } else {
          nextState = nextState.copyWith(
            cashFound: nextState.cashFound + 25,
            points: math.max(0, nextState.points - 3),
            health: _clamp(nextState.health - 12, 0, 100),
          );
          nextState = _appendJournal(
            nextState,
            'Без карты пещера оказалась опасной: добыча мала, ущерб велик.',
          );
          message = 'Без карты пещера оказалась опасной.';
          eventType = GameEventType.damage;
        }
    }

    return GameActionResult(
      state: _refreshAchievements(nextState, content),
      message: message,
      eventType: eventType,
    );
  }

  GameActionResult buyEquipment(
    GameState state,
    GameContent content, {
    required String equipmentId,
    required String title,
    required int cost,
  }) {
    if (!state.planLocked) {
      return GameActionResult(
        state: state,
        message: 'Сначала утвердите бюджет.',
      );
    }
    if (state.finished) {
      return GameActionResult(state: state, message: 'Игра уже завершена.');
    }

    final alreadyPurchased =
        (equipmentId == 'axe' && state.hasAxe) ||
        (equipmentId == 'tent' && state.hasTent) ||
        (equipmentId == 'map' && state.hasMap) ||
        (equipmentId == 'cheap_raft' && state.hasCheapRaft) ||
        (equipmentId == 'strong_raft' && state.hasStrongRaft);
    if (alreadyPurchased) {
      return GameActionResult(
        state: state,
        message: 'Этот предмет уже куплен.',
      );
    }

    final charge = _charge(
      state: state,
      amount: cost,
      bucket: BudgetBucket.lifestyle,
      label: title,
    );
    if (!charge.success) {
      return GameActionResult(state: state, message: charge.message);
    }

    var nextState = charge.state;
    if (equipmentId == 'axe') {
      nextState = nextState.copyWith(
        hasAxe: true,
        points: nextState.points + 12,
      );
    } else if (equipmentId == 'tent') {
      nextState = nextState.copyWith(
        hasTent: true,
        points: nextState.points + 10,
      );
    } else if (equipmentId == 'map') {
      nextState = nextState.copyWith(
        hasMap: true,
        points: nextState.points + 14,
      );
    } else if (equipmentId == 'cheap_raft') {
      nextState = nextState.copyWith(
        hasCheapRaft: true,
        raftProgress: _clamp(nextState.raftProgress + 35, 0, 100),
        points: nextState.points + 6,
      );
    } else if (equipmentId == 'strong_raft') {
      nextState = nextState.copyWith(
        hasStrongRaft: true,
        raftProgress: _clamp(nextState.raftProgress + 45, 0, 100),
        points: nextState.points + 18,
      );
    }

    nextState = _appendJournal(nextState, 'Куплен предмет "$title".');

    return GameActionResult(
      state: _refreshAchievements(nextState, content),
      message: '$title куплен.',
      eventType: GameEventType.purchase,
    );
  }

  GameActionResult buyLesson(
    GameState state,
    GameContent content,
    LearningLesson lesson,
  ) {
    if (!state.planLocked) {
      return GameActionResult(
        state: state,
        message: 'Сначала утвердите бюджет.',
      );
    }
    if (state.completedLessons.contains(lesson.id)) {
      return GameActionResult(state: state, message: 'Урок уже изучен.');
    }

    final charge = _charge(
      state: state,
      amount: lesson.cost,
      bucket: BudgetBucket.lifestyle,
      label: 'Обучение: ${lesson.title}',
    );
    if (!charge.success) {
      return GameActionResult(state: state, message: charge.message);
    }

    var nextState = charge.state.copyWith(
      intuition: _clamp(state.intuition + lesson.intuitionBoost, 0, 5),
      points: charge.state.points + lesson.rewardPoints,
      completedLessons: {
        ...charge.state.completedLessons,
        lesson.id,
      },
    );

    if (lesson.id == 'compound') {
      nextState = nextState.copyWith(points: nextState.points + 10);
    }

    nextState = _appendJournal(
      nextState,
      'Изучен урок "${lesson.title}".',
    );

    return GameActionResult(
      state: _refreshAchievements(nextState, content),
      message: 'Урок изучен. ${lesson.benefitText}',
      eventType: GameEventType.lesson,
    );
  }

  GameActionResult answerQuiz(
    GameState state,
    GameContent content,
    QuizQuestion question,
    int selectedIndex,
  ) {
    if (state.completedQuizzes.contains(question.id)) {
      return GameActionResult(state: state, message: 'Вопрос дня уже решён.');
    }

    final isCorrect = selectedIndex == question.correctIndex;
    var nextState = state.copyWith(
      completedQuizzes: {
        ...state.completedQuizzes,
        question.id,
      },
      points: isCorrect ? state.points + 25 : math.max(0, state.points - 5),
      intuition:
          isCorrect ? _clamp(state.intuition + 1, 0, 5) : state.intuition,
    );

    nextState = _appendJournal(
      nextState,
      isCorrect
          ? 'Верный ответ на вопрос дня.'
          : 'Ошибка в вопросе дня напомнила о цене неверных расчётов.',
    );

    return GameActionResult(
      state: _refreshAchievements(nextState, content),
      message:
          isCorrect ? 'Верно. ${question.explanation}' : 'Неверно. ${question.explanation}',
      eventType: isCorrect ? GameEventType.question : GameEventType.damage,
    );
  }

  GameActionResult saveToGoal(
    GameState state,
    GameContent content,
    FinancialGoal goal,
  ) {
    if (!state.planLocked) {
      return GameActionResult(
        state: state,
        message: 'Сначала распределите зарплату.',
      );
    }

    final current = state.goalProgress[goal.id] ?? 0;
    final remaining = goal.targetAmount - current;
    if (remaining <= 0) {
      return GameActionResult(state: state, message: 'Цель уже закрыта.');
    }

    final amount = math.min(60, remaining);
    final charge = _charge(
      state: state,
      amount: amount,
      bucket: BudgetBucket.savings,
      label: 'Пополнение цели "${goal.title}"',
      allowCashFallback: false,
    );
    if (!charge.success) {
      return GameActionResult(state: state, message: charge.message);
    }

    final updatedGoals = Map<String, int>.from(charge.state.goalProgress)
      ..[goal.id] = current + amount;

    var nextState = charge.state.copyWith(
      goalProgress: updatedGoals,
      points: charge.state.points +
          (charge.state.completedLessons.contains('compound') ? 14 : 10),
    );
    nextState = _appendJournal(
      nextState,
      'На цель "${goal.title}" отложено $amount монет.',
    );

    return GameActionResult(
      state: _refreshAchievements(nextState, content),
      message: 'Накопления пополнены.',
      eventType: GameEventType.reward,
    );
  }

  GameActionResult takeLoan(GameState state, GameContent content) {
    if (!state.planLocked) {
      return GameActionResult(
        state: state,
        message: 'Сначала утвердите бюджет.',
      );
    }
    if (state.debt > 0) {
      return GameActionResult(
        state: state,
        message: 'Сначала погасите текущий долг.',
      );
    }

    final loanAmount = state.loanRequestedAmount;
    var nextState = state.copyWith(
      debt: loanAmount,
      loanGraceDaysLeft: _loanGraceDays,
      cashFound: state.cashFound + loanAmount,
      creditScore: _clamp(state.creditScore - math.max(4, loanAmount ~/ 40), 0, 100),
      points: math.max(0, state.points - 6),
    );
    nextState = _appendJournal(
      nextState,
      'Получен долг на $loanAmount монет. Льготный период по процентам: $_loanGraceDays дня.',
    );

    return GameActionResult(
      state: _refreshAchievements(nextState, content),
      message: 'Вы взяли в долг $loanAmount монет.',
      eventType: GameEventType.purchase,
    );
  }

  GameActionResult repayLoan(GameState state, GameContent content) {
    if (state.debt == 0) {
      return GameActionResult(state: state, message: 'Долгов нет.');
    }

    final charge = _charge(
      state: state,
      amount: state.debt,
      bucket: BudgetBucket.lifestyle,
      label: 'Погашение долга',
    );
    if (!charge.success) {
      return GameActionResult(state: state, message: charge.message);
    }

    var nextState = charge.state.copyWith(
      debt: 0,
      loanGraceDaysLeft: 0,
      creditScore: _clamp(charge.state.creditScore + 10, 0, 100),
      points: charge.state.points + 18,
    );
    nextState = _appendJournal(nextState, 'Долг погашен вовремя.');

    return GameActionResult(
      state: _refreshAchievements(nextState, content),
      message: 'Долг успешно погашен.',
      eventType: GameEventType.purchase,
    );
  }

  GameActionResult attemptEscape(GameState state, GameContent content) {
    if (!state.planLocked) {
      return GameActionResult(
        state: state,
        message: 'Сначала утвердите бюджет.',
      );
    }
    if (state.raftProgress < 100) {
      return GameActionResult(
        state: state,
        message: 'Плот ещё не готов.',
      );
    }

    if (state.hasCheapRaft && !state.hasStrongRaft) {
      final finishedState = _finishGame(
        state.copyWith(health: 0),
        content,
        escaped: false,
        title: 'Дешёвый плот подвёл',
        text:
            'Экономия на критически важной покупке оказалась роковой. Это урок о ложной выгоде.',
      );
      return GameActionResult(
        state: finishedState,
        message: 'Побег закончился неудачей.',
        eventType: GameEventType.ending,
      );
    }

    if (!state.hasStrongRaft) {
      return GameActionResult(
        state: state,
        message: 'Нужен надёжный плот.',
      );
    }

    if (!state.hasMap && state.intuition < 3) {
      final nextState = _appendJournal(
        state.copyWith(health: _clamp(state.health - 15, 0, 100)),
        'Плот готов, но без карты и опыта маршрут оказался слишком сложным.',
      );
      return GameActionResult(
        state: nextState,
        message: 'Нужна карта или более сильная финансовая интуиция.',
        eventType: GameEventType.damage,
      );
    }

    final finishedState = _finishGame(
      state.copyWith(points: state.points + 40),
      content,
      escaped: true,
      title: 'Остров позади',
      text:
          'Вы смогли выбраться раньше конца месяца и доказали, что грамотное планирование помогает пережить кризис.',
    );

    return GameActionResult(
      state: finishedState,
      message: 'Поздравляем, вы покинули остров.',
      eventType: GameEventType.ending,
    );
  }

  GameActionResult buyReward(
    GameState state,
    GameContent content,
    RewardItem reward,
  ) {
    if (state.purchasedRewards.contains(reward.id)) {
      return GameActionResult(state: state, message: 'Награда уже получена.');
    }
    if (state.points < reward.pointsCost) {
      return GameActionResult(state: state, message: 'Недостаточно баллов.');
    }

    var nextState = state.copyWith(
      points: state.points - reward.pointsCost,
      purchasedRewards: {
        ...state.purchasedRewards,
        reward.id,
      },
    );
    nextState = _appendJournal(
      nextState,
      'Баллы обменяны на награду "${reward.title}".',
    );

    return GameActionResult(
      state: _refreshAchievements(nextState, content),
      message: 'Мерч получен.',
      eventType: GameEventType.reward,
    );
  }

  GameState reset(GameContent content) => createInitialState(content);

  String? _validateExploration(GameState state) {
    if (!state.planLocked) {
      return 'Сначала утвердите бюджет и только потом отправляйтесь в экспедицию.';
    }
    if (state.finished) {
      return 'Игра уже завершена.';
    }
    if (state.expeditionTakenToday) {
      return 'Сегодня уже была экспедиция. Завершите день.';
    }
    return null;
  }

  _ChargeResult _charge({
    required GameState state,
    required int amount,
    required BudgetBucket bucket,
    required String label,
    bool allowCashFallback = true,
  }) {
    final bucketValue = switch (bucket) {
      BudgetBucket.essentials => state.essentialsLeft,
      BudgetBucket.lifestyle => state.lifestyleLeft,
      BudgetBucket.savings => state.savingsLeft,
    };
    final available = bucketValue + (allowCashFallback ? state.cashFound : 0);
    if (available < amount) {
      return _ChargeResult(
        state: state,
        success: false,
        message: 'Не хватает монет на: $label.',
      );
    }

    var nextState = state;
    var remaining = amount;

    if (bucket == BudgetBucket.essentials) {
      final paid = math.min(nextState.essentialsLeft, remaining);
      nextState = nextState.copyWith(essentialsLeft: nextState.essentialsLeft - paid);
      remaining -= paid;
    } else if (bucket == BudgetBucket.lifestyle) {
      final paid = math.min(nextState.lifestyleLeft, remaining);
      nextState = nextState.copyWith(lifestyleLeft: nextState.lifestyleLeft - paid);
      remaining -= paid;
    } else {
      final paid = math.min(nextState.savingsLeft, remaining);
      nextState = nextState.copyWith(savingsLeft: nextState.savingsLeft - paid);
      remaining -= paid;
    }

    if (remaining > 0) {
      nextState = nextState.copyWith(cashFound: nextState.cashFound - remaining);
    }

    nextState = _appendJournal(nextState, '$label: потрачено $amount монет.');

    return _ChargeResult(
      state: nextState,
      success: true,
      message: '$label оплачен.',
    );
  }

  GameState _finishGame(
    GameState state,
    GameContent content, {
    required bool escaped,
    required String title,
    required String text,
  }) {
    final goalsReached = content.goals.where((goal) {
      return (state.goalProgress[goal.id] ?? 0) >= goal.targetAmount;
    }).length;
    final totalSaved =
        state.goalProgress.values.fold<int>(0, (sum, item) => sum + item);
    final adjustedPoints = goalsReached == 0 ? math.max(0, state.points - 15) : state.points;
    final goalComment = goalsReached == 0
        ? '\nФинансовые цели не выполнены: ни одна цель не была закрыта, поэтому итоговая оценка снижена.'
        : '';

    final finishedState = state.copyWith(
      finished: true,
      escaped: escaped,
      points: adjustedPoints,
      endingTitle: title,
      endingText:
          '$text$goalComment\n\nИтог: баллы $adjustedPoints, накоплено $totalSaved монет, целей закрыто $goalsReached из ${content.goals.length}, кредитная репутация ${state.creditLabel}.',
    );

    return _refreshAchievements(finishedState, content);
  }

  GameState _appendJournal(GameState state, String text) {
    final updated = <JournalEntry>[
      JournalEntry(day: state.day, text: text),
      ...state.journal,
    ];
    return state.copyWith(journal: updated.take(12).toList());
  }

  GameState _refreshAchievements(GameState state, GameContent content) {
    final achievements = Set<String>.from(state.achievements);
    final totalSaved =
        state.goalProgress.values.fold<int>(0, (sum, item) => sum + item);

    if (totalSaved >= 300) {
      achievements.add('Финансовая подушка');
    }
    if (totalSaved >= 520 && state.debt == 0) {
      achievements.add('Инвестор года');
    }
    if (state.lifestyleLeft <= 40 && state.savingsLeft <= 30 && totalSaved < 120) {
      achievements.add('Транжира');
    }
    if (state.creditScore <= 25) {
      achievements.add('Опасный заёмщик');
    }
    if (state.escaped && state.day <= 24) {
      achievements.add('Побег раньше срока');
    }
    if (state.completedLessons.length == content.lessons.length &&
        state.completedQuizzes.length >= 8) {
      achievements.add('Ученик гуру');
    }
    if (state.purchasedRewards.isNotEmpty) {
      achievements.add('Коллекционер мерча');
    }

    return state.copyWith(achievements: achievements);
  }

  int _initialFoodStock(GameContent content) {
    final groceries = content.fixedExpenses.firstWhere(
      (expense) => expense.id == 'groceries',
      orElse: () => FixedExpense(
        id: 'groceries',
        title: 'Продукты на старт',
        amount: content.dailyFoodCost * 10,
      ),
    );
    return groceries.amount ~/ content.dailyFoodCost;
  }

  int _clamp(int value, int min, int max) {
    if (value < min) {
      return min;
    }
    if (value > max) {
      return max;
    }
    return value;
  }
}

class _ChargeResult {
  const _ChargeResult({
    required this.state,
    required this.success,
    required this.message,
  });

  final GameState state;
  final bool success;
  final String message;
}
