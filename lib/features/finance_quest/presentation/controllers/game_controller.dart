import 'package:flutter/foundation.dart';

import '../../domain/entities/game_content.dart';
import '../../domain/entities/game_state.dart';
import '../../domain/repositories/game_content_repository.dart';
import '../../domain/usecases/finance_game_engine.dart';

class GameController extends ChangeNotifier {
  GameController({
    required GameContentRepository repository,
    required FinanceGameEngine engine,
  })  : _engine = engine,
        _content = repository.load() {
    _state = engine.createInitialState(_content);
  }

  final FinanceGameEngine _engine;
  final GameContent _content;
  late GameState _state;
  String _lastMessage = '';
  GameEventType _lastEventType = GameEventType.info;
  int _feedbackToken = 0;

  GameContent get content => _content;
  GameState get state => _state;
  String get lastMessage => _lastMessage;
  GameEventType get lastEventType => _lastEventType;
  int get feedbackToken => _feedbackToken;

  void selectTab(int index) {
    _state = _engine.updateTab(_state, index);
    notifyListeners();
  }

  void updateBudget({
    int? essentialsPercent,
    int? lifestylePercent,
  }) {
    _state = _engine.updateBudgetPlan(
      _state,
      essentialsPercent: essentialsPercent,
      lifestylePercent: lifestylePercent,
    );
    notifyListeners();
  }

  void updateLoanRequestAmount(int amount) {
    _state = _engine.updateLoanRequestAmount(_state, amount);
    notifyListeners();
  }

  String confirmBudget() => _commit(_engine.confirmBudget(_state, _content));

  String advanceDay() => _commit(_engine.advanceDay(_state, _content));

  String restockFood() => _commit(_engine.restockFood(_state, _content));

  String explore(AdventureLocation location) =>
      _commit(_engine.explore(_state, _content, location));

  String buyEquipment({
    required String equipmentId,
    required String title,
    required int cost,
  }) {
    return _commit(
      _engine.buyEquipment(
        _state,
        _content,
        equipmentId: equipmentId,
        title: title,
        cost: cost,
      ),
    );
  }

  String buyLesson(LearningLesson lesson) =>
      _commit(_engine.buyLesson(_state, _content, lesson));

  String answerQuiz(QuizQuestion question, int selectedIndex) =>
      _commit(_engine.answerQuiz(_state, _content, question, selectedIndex));

  String saveToGoal(FinancialGoal goal) =>
      _commit(_engine.saveToGoal(_state, _content, goal));

  String takeLoan() => _commit(_engine.takeLoan(_state, _content));

  String repayLoan() => _commit(_engine.repayLoan(_state, _content));

  String attemptEscape() => _commit(_engine.attemptEscape(_state, _content));

  String buyReward(RewardItem reward) =>
      _commit(_engine.buyReward(_state, _content, reward));

  void reset() {
    _state = _engine.reset(_content);
    _lastMessage = '';
    _lastEventType = GameEventType.info;
    notifyListeners();
  }

  String _commit(GameActionResult result) {
    _state = result.state;
    _lastMessage = result.message;
    _lastEventType = result.eventType;
    _feedbackToken++;
    notifyListeners();
    return result.message;
  }
}
