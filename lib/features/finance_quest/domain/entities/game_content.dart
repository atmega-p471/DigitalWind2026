enum BudgetBucket { essentials, lifestyle, savings }

enum AdventureLocation { beach, forest, cave }

class FixedExpense {
  const FixedExpense({
    required this.id,
    required this.title,
    required this.amount,
  });

  final String id;
  final String title;
  final int amount;
}

class LearningLesson {
  const LearningLesson({
    required this.id,
    required this.title,
    required this.summary,
    required this.benefitText,
    required this.cost,
    required this.rewardPoints,
    required this.intuitionBoost,
  });

  final String id;
  final String title;
  final String summary;
  final String benefitText;
  final int cost;
  final int rewardPoints;
  final int intuitionBoost;
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.question,
    required this.answers,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String question;
  final List<String> answers;
  final int correctIndex;
  final String explanation;
}

class RewardItem {
  const RewardItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.pointsCost,
  });

  final String id;
  final String title;
  final String subtitle;
  final int pointsCost;
}

class FinancialGoal {
  const FinancialGoal({
    required this.id,
    required this.title,
    required this.targetAmount,
  });

  final String id;
  final String title;
  final int targetAmount;
}

class GameContent {
  const GameContent({
    required this.salary,
    required this.dailyFoodCost,
    required this.foodRestockPack,
    required this.fixedExpenses,
    required this.lessons,
    required this.quizzes,
    required this.rewards,
    required this.goals,
  });

  final int salary;
  final int dailyFoodCost;
  final int foodRestockPack;
  final List<FixedExpense> fixedExpenses;
  final List<LearningLesson> lessons;
  final List<QuizQuestion> quizzes;
  final List<RewardItem> rewards;
  final List<FinancialGoal> goals;
}
