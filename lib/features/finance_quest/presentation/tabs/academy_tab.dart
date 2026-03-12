import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/entities/game_content.dart';
import '../controllers/game_controller.dart';
import '../widgets/section_card.dart';

class AcademyTab extends StatelessWidget {
  const AcademyTab({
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
    final todayQuestion =
        content.quizzes[(state.day - 1).clamp(0, content.quizzes.length - 1)];
    final solved = state.completedQuizzes.contains(todayQuestion.id);
    final optionOrder = _buildOptionOrder(todayQuestion, state.day);

    return Column(
      children: [
        SectionCard(
          title: 'Гуру финансов',
          subtitle: 'Покупайте уроки и открывайте эффекты.',
          child: Column(
            children: content.lessons.map((lesson) {
              final learned = state.completedLessons.contains(lesson.id);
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
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              lesson.title,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          Text('${lesson.cost}'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: Text(
                          learned
                              ? lesson.summary
                              : 'Содержание откроется после покупки.',
                          key: ValueKey('${lesson.id}-$learned'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF1FF),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          learned
                              ? 'Эффект активен: ${lesson.benefitText}'
                              : 'Эффект после покупки: ${lesson.benefitText}',
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonal(
                          onPressed: learned || state.finished
                              ? null
                              : () => onMessage(controller.buyLesson(lesson)),
                          child: Text(learned ? 'Изучено' : 'Купить урок'),
                        ),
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
          title: 'Вопрос дня',
          subtitle: 'Один новый вопрос на день.',
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text('${state.day}/30'),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.04, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Container(
              key: ValueKey(todayQuestion.id),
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
                    todayQuestion.question,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 10),
                  ...optionOrder.map(
                    (answerIndex) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: solved || state.finished
                              ? null
                              : () => onMessage(
                                    controller.answerQuiz(
                                      todayQuestion,
                                      answerIndex,
                                    ),
                                  ),
                          child: Text(todayQuestion.answers[answerIndex]),
                        ),
                      ),
                    ),
                  ),
                  if (solved) ...[
                    const SizedBox(height: 8),
                    Text(todayQuestion.explanation),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'Журнал решений',
          subtitle: 'Последние события.',
          child: Column(
            children: state.journal
                .map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF3A7BFF),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text('День ${entry.day}. ${entry.text}'),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  List<int> _buildOptionOrder(QuizQuestion question, int day) {
    final random = math.Random(
      question.id.codeUnits.fold<int>(day, (sum, item) => sum + item),
    );
    final indexes = List<int>.generate(question.answers.length, (index) => index);
    for (var i = indexes.length - 1; i > 0; i--) {
      final j = random.nextInt(i + 1);
      final temp = indexes[i];
      indexes[i] = indexes[j];
      indexes[j] = temp;
    }
    return indexes;
  }
}
