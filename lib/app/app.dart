import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../features/finance_quest/data/repositories/local_game_content_repository.dart';
import '../features/finance_quest/domain/usecases/finance_game_engine.dart';
import '../features/finance_quest/presentation/controllers/game_controller.dart';
import '../features/finance_quest/presentation/pages/finance_quest_page.dart';

class FinanceQuestApp extends StatefulWidget {
  const FinanceQuestApp({super.key});

  @override
  State<FinanceQuestApp> createState() => _FinanceQuestAppState();
}

class _FinanceQuestAppState extends State<FinanceQuestApp> {
  late final GameController _controller;

  @override
  void initState() {
    super.initState();
    _controller = GameController(
      repository: LocalGameContentRepository(),
      engine: FinanceGameEngine(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finance Quest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: FinanceQuestPage(controller: _controller),
    );
  }
}
