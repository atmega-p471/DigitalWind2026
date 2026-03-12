class BudgetPlan {
  const BudgetPlan({
    required this.essentialsPercent,
    required this.lifestylePercent,
  });

  final int essentialsPercent;
  final int lifestylePercent;

  int get savingsPercent => 100 - essentialsPercent - lifestylePercent;

  BudgetPlan copyWith({
    int? essentialsPercent,
    int? lifestylePercent,
  }) {
    return BudgetPlan(
      essentialsPercent: essentialsPercent ?? this.essentialsPercent,
      lifestylePercent: lifestylePercent ?? this.lifestylePercent,
    );
  }
}

class JournalEntry {
  const JournalEntry({
    required this.day,
    required this.text,
  });

  final int day;
  final String text;
}

class GameState {
  const GameState({
    required this.day,
    required this.health,
    required this.points,
    required this.intuition,
    required this.creditScore,
    required this.debt,
    required this.loanGraceDaysLeft,
    required this.loanRequestedAmount,
    required this.raftProgress,
    required this.cashFound,
    required this.foodRations,
    required this.essentialsLeft,
    required this.lifestyleLeft,
    required this.savingsLeft,
    required this.planLocked,
    required this.expeditionTakenToday,
    required this.hasAxe,
    required this.hasTent,
    required this.hasMap,
    required this.hasCheapRaft,
    required this.hasStrongRaft,
    required this.finished,
    required this.escaped,
    required this.endingTitle,
    required this.endingText,
    required this.selectedTab,
    required this.budgetPlan,
    required this.goalProgress,
    required this.completedLessons,
    required this.completedQuizzes,
    required this.purchasedRewards,
    required this.achievements,
    required this.journal,
  });

  final int day;
  final int health;
  final int points;
  final int intuition;
  final int creditScore;
  final int debt;
  final int loanGraceDaysLeft;
  final int loanRequestedAmount;
  final int raftProgress;
  final int cashFound;
  final int foodRations;
  final int essentialsLeft;
  final int lifestyleLeft;
  final int savingsLeft;
  final bool planLocked;
  final bool expeditionTakenToday;
  final bool hasAxe;
  final bool hasTent;
  final bool hasMap;
  final bool hasCheapRaft;
  final bool hasStrongRaft;
  final bool finished;
  final bool escaped;
  final String endingTitle;
  final String endingText;
  final int selectedTab;
  final BudgetPlan budgetPlan;
  final Map<String, int> goalProgress;
  final Set<String> completedLessons;
  final Set<String> completedQuizzes;
  final Set<String> purchasedRewards;
  final Set<String> achievements;
  final List<JournalEntry> journal;

  int get liquidity =>
      essentialsLeft + lifestyleLeft + savingsLeft + cashFound;

  String get intuitionLabel {
    if (intuition <= 0) return 'Начальная';
    if (intuition == 1) return 'Растёт';
    if (intuition == 2) return 'Уверенная';
    if (intuition == 3) return 'Сильная';
    return 'Экспертная';
  }

  String get creditLabel {
    if (creditScore >= 75) return 'Надёжная';
    if (creditScore >= 55) return 'Стабильная';
    if (creditScore >= 35) return 'Рискованная';
    return 'Проблемная';
  }

  bool get hasActiveDebt => debt > 0;

  GameState copyWith({
    int? day,
    int? health,
    int? points,
    int? intuition,
    int? creditScore,
    int? debt,
    int? loanGraceDaysLeft,
    int? loanRequestedAmount,
    int? raftProgress,
    int? cashFound,
    int? foodRations,
    int? essentialsLeft,
    int? lifestyleLeft,
    int? savingsLeft,
    bool? planLocked,
    bool? expeditionTakenToday,
    bool? hasAxe,
    bool? hasTent,
    bool? hasMap,
    bool? hasCheapRaft,
    bool? hasStrongRaft,
    bool? finished,
    bool? escaped,
    String? endingTitle,
    String? endingText,
    int? selectedTab,
    BudgetPlan? budgetPlan,
    Map<String, int>? goalProgress,
    Set<String>? completedLessons,
    Set<String>? completedQuizzes,
    Set<String>? purchasedRewards,
    Set<String>? achievements,
    List<JournalEntry>? journal,
  }) {
    return GameState(
      day: day ?? this.day,
      health: health ?? this.health,
      points: points ?? this.points,
      intuition: intuition ?? this.intuition,
      creditScore: creditScore ?? this.creditScore,
      debt: debt ?? this.debt,
      loanGraceDaysLeft: loanGraceDaysLeft ?? this.loanGraceDaysLeft,
      loanRequestedAmount: loanRequestedAmount ?? this.loanRequestedAmount,
      raftProgress: raftProgress ?? this.raftProgress,
      cashFound: cashFound ?? this.cashFound,
      foodRations: foodRations ?? this.foodRations,
      essentialsLeft: essentialsLeft ?? this.essentialsLeft,
      lifestyleLeft: lifestyleLeft ?? this.lifestyleLeft,
      savingsLeft: savingsLeft ?? this.savingsLeft,
      planLocked: planLocked ?? this.planLocked,
      expeditionTakenToday: expeditionTakenToday ?? this.expeditionTakenToday,
      hasAxe: hasAxe ?? this.hasAxe,
      hasTent: hasTent ?? this.hasTent,
      hasMap: hasMap ?? this.hasMap,
      hasCheapRaft: hasCheapRaft ?? this.hasCheapRaft,
      hasStrongRaft: hasStrongRaft ?? this.hasStrongRaft,
      finished: finished ?? this.finished,
      escaped: escaped ?? this.escaped,
      endingTitle: endingTitle ?? this.endingTitle,
      endingText: endingText ?? this.endingText,
      selectedTab: selectedTab ?? this.selectedTab,
      budgetPlan: budgetPlan ?? this.budgetPlan,
      goalProgress: goalProgress ?? Map<String, int>.from(this.goalProgress),
      completedLessons:
          completedLessons ?? Set<String>.from(this.completedLessons),
      completedQuizzes:
          completedQuizzes ?? Set<String>.from(this.completedQuizzes),
      purchasedRewards:
          purchasedRewards ?? Set<String>.from(this.purchasedRewards),
      achievements: achievements ?? Set<String>.from(this.achievements),
      journal: journal ?? List<JournalEntry>.from(this.journal),
    );
  }
}
