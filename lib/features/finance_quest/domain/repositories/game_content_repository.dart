import '../entities/game_content.dart';

abstract class GameContentRepository {
  GameContent load();
}
