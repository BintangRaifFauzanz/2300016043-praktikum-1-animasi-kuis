import 'dart:math' as math;
import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'view_model.dart';

class QuestionScreen extends StatefulWidget {
  const QuestionScreen({super.key});

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  late final QuizViewModel viewModel = QuizViewModel(
    onGameOver: _handleGameOver,
  );
  bool _isGameOver = false;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            actions: [
              TextButton(
                onPressed:
                    viewModel.hasNextQuestion && viewModel.didAnswerQuestion
                    ? () {
                        viewModel.getNextQuestion();
                      }
                    : null,
                child: const Text('Next'),
              ),
            ],
          ),
          body: Center(
            child: Column(
              children: [
                QuestionCard(question: viewModel.currentQuestion?.question),
                const SizedBox(height: 8),
                if (_isGameOver)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: OpenContainer<void>(
                      transitionDuration: const Duration(milliseconds: 500),
                      closedShape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      closedColor: Theme.of(context).colorScheme.primaryContainer,
                      openBuilder: (context, action) => GameOverScreen(
                        score: viewModel.score,
                        totalQuestions: viewModel.totalQuestions,
                      ),
                      closedBuilder: (context, openContainer) => ListTile(
                        leading: const Icon(Icons.flag_circle),
                        title: const Text('Kuis Selesai — Lihat Hasil Akhir'),
                        subtitle: Text('Skor kamu: ${viewModel.score}'),
                        trailing: const Icon(Icons.open_in_full),
                        onTap: openContainer,
                      ),
                    ),
                  ),
                const Spacer(),
                AnswerCards(
                  onTapped: (index) {
                    viewModel.checkAnswer(index);
                  },
                  answers: viewModel.currentQuestion?.possibleAnswers ?? [],
                  correctAnswer: viewModel.didAnswerQuestion
                      ? viewModel.currentQuestion?.correctAnswer
                      : null,
                ),
                StatusBar(viewModel: viewModel),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleGameOver() {
    setState(() {
      _isGameOver = true;
    });
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (context, animation, secondaryAnimation) => GameOverScreen(
          score: viewModel.score,
          totalQuestions: viewModel.totalQuestions,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeScaleTransition(
            animation: animation,
            child: child,
          );
        },
      ),
    );
  }
}

class GameOverScreen extends StatelessWidget {
  final int score;
  final int totalQuestions;

  const GameOverScreen({
    super.key,
    required this.score,
    required this.totalQuestions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Over'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.workspace_premium,
                    size: 64,
                    color: Colors.cyan,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Kuis Selesai!',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Skor Akhir: $score / $totalQuestions',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                    child: const Text('Kembali ke Menu Utama'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class QuestionCard extends StatelessWidget {
  final String? question;

  const QuestionCard({required this.question, super.key});

  @override
  Widget build(BuildContext context) {
    return PageTransitionSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, primaryAnimation, secondaryAnimation) {
        return SharedAxisTransition(
          animation: primaryAnimation,
          secondaryAnimation: secondaryAnimation,
          transitionType: SharedAxisTransitionType.horizontal,
          child: child,
        );
      },
      child: Card(
        key: ValueKey(question),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Text(
            question ?? '',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
      ),
    );
  }
}

class AnswerCards extends StatelessWidget {
  final List<String> answers;
  final ValueChanged<int> onTapped;
  final int? correctAnswer;

  const AnswerCards({
    required this.answers,
    required this.onTapped,
    required this.correctAnswer,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 3.4,
      children: List.generate(answers.length, (index) {
        var color = Theme.of(context).colorScheme.primaryContainer;
        if (correctAnswer == index) {
          color = Theme.of(context).colorScheme.tertiaryContainer;
        }
        return CardFlipEffect(
          delayAmount: index.toDouble() / 2,
          child: Card.filled(
            key: ValueKey(answers[index]),
            color: color,
            elevation: 2,
            margin: const EdgeInsets.all(6),
            clipBehavior: Clip.hardEdge,
            child: InkWell(
              onTap: () => onTapped(index),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Center(
                  child: Text(
                    answers.length > index ? answers[index] : '',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class CardFlipEffect extends StatefulWidget {
  final Widget child;
  final double delayAmount;
  final Duration duration;

  const CardFlipEffect({
    super.key,
    required this.child,
    this.delayAmount = 0,
    this.duration = const Duration(milliseconds: 600),
  });

  @override
  State<CardFlipEffect> createState() => _CardFlipEffectState();
}

class _CardFlipEffectState extends State<CardFlipEffect>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _animationWithDelay;
  Widget? _previousChild;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _setupAnimation();
  }

  void _setupAnimation() {
    _animationWithDelay = TweenSequence<double>([
      if (widget.delayAmount > 0)
        TweenSequenceItem<double>(
          tween: ConstantTween<double>(0.0),
          weight: widget.delayAmount,
        ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        weight: 1.0,
      ),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(covariant CardFlipEffect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.delayAmount != widget.delayAmount) {
      _setupAnimation();
    }
    if (oldWidget.child.key != widget.child.key) {
      _previousChild = oldWidget.child;
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationWithDelay,
      builder: (context, child) {
        final value = _animationWithDelay.value;
        final isAnimating = _controller.isAnimating && value < 1.0;

        if (!isAnimating) {
          return child!;
        }

        final bool showNewChild = value >= 0.5;
        final double angle = showNewChild
            ? (value - 1.0) * math.pi
            : value * math.pi;

        final Widget displayedChild = showNewChild
            ? child!
            : (_previousChild ?? child!);

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(angle),
          child: displayedChild,
        );
      },
      child: widget.child,
    );
  }
}

class AnimatedScoreIcon extends StatelessWidget {
  final bool isActive;
  final Duration _duration = const Duration(milliseconds: 900);
  final Curve _curve = Curves.elasticOut;

  const AnimatedScoreIcon({super.key, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isActive ? 1.15 : 0.65,
      curve: _curve,
      duration: _duration,
      child: TweenAnimationBuilder<Color?>(
        curve: _curve,
        duration: _duration,
        tween: ColorTween(
          begin: Colors.grey.shade400,
          end: isActive ? Colors.cyan.shade600 : Colors.grey.shade400,
        ),
        builder: (context, color, child) {
          return Icon(
            Icons.workspace_premium,
            size: 32,
            color: color,
          );
        },
      ),
    );
  }
}

class AnimatedQuizProgressBar extends StatelessWidget {
  final int answeredCount;
  final int totalQuestions;

  const AnimatedQuizProgressBar({
    super.key,
    required this.answeredCount,
    required this.totalQuestions,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = totalQuestions == 0
        ? 0.0
        : (answeredCount / totalQuestions).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          height: 8,
          width: constraints.maxWidth,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(999),
          ),
          alignment: Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            width: constraints.maxWidth * progress,
            height: 8,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        );
      },
    );
  }
}

class StatusBar extends StatelessWidget {
  final QuizViewModel viewModel;

  const StatusBar({required this.viewModel, super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedQuizProgressBar(
              answeredCount: viewModel.answeredQuestionCount,
              totalQuestions: viewModel.totalQuestions,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                viewModel.totalQuestions,
                (index) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: AnimatedScoreIcon(isActive: index < viewModel.score),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  'Question ${viewModel.answeredQuestionCount} / ${viewModel.totalQuestions}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  'Score: ${viewModel.score}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}