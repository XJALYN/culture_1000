import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import '../models/question.dart';
import '../providers/game_provider.dart';
import '../theme/game_theme.dart';

class QuizScreen extends StatefulWidget {
  final List<Question> questions;
  final String title;
  final bool isStageMode;
  final int? stageNumber;

  const QuizScreen({
    super.key,
    required this.questions,
    required this.title,
    this.isStageMode = false,
    this.stageNumber,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  String? _selectedAnswer;
  bool _answered = false;
  int _wrongStreak = 0;
  bool _isStageFailed = false;
  late AnimationController _controller;
  late ConfettiController _confettiController;
  int _correctCount = 0;

  String _resolveDisplayTitle() {
    final rawTitle = widget.title.trim();
    if (rawTitle.isEmpty || rawTitle.startsWith('QuizScreen.')) {
      return widget.isStageMode ? '闯关答题' : '答题练习';
    }
    return rawTitle;
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Question get _currentQuestion => widget.questions[_currentIndex];

  void _selectAnswer(String answer) {
    if (_answered) return;

    setState(() {
      _selectedAnswer = answer;
      _answered = true;
    });

    final isCorrect = answer == _currentQuestion.answer;
    if (isCorrect) {
      _correctCount++;
      _wrongStreak = 0;
      _confettiController.play();
      HapticFeedback.lightImpact();
    } else {
      if (widget.isStageMode) {
        _wrongStreak++;
      }
      HapticFeedback.heavyImpact();
    }

    context.read<GameProvider>().recordAnswer(
      _currentQuestion,
      answer,
      countCategoryProgress: false,
    );

    _controller.forward();

    if (widget.isStageMode && _wrongStreak >= 2) {
      _isStageFailed = true;
      Future.delayed(const Duration(milliseconds: 350), () {
        if (!mounted) return;
        _showResult(isFailed: true);
      });
    }
  }

  void _nextQuestion() {
    if (_currentIndex < widget.questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _answered = false;
      });
      _controller.reset();
    } else {
      _showResult();
    }
  }

  void _showResult({bool isFailed = false}) {
    if (widget.isStageMode && !isFailed) {
      context.read<GameProvider>().completeStage(
        widget.title,
        widget.questions.length,
      );
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: GameTheme.surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Center(
          child: Text(
            isFailed
                ? '本关失败'
                : (widget.isStageMode ? '本关已通关' : '挑战完成'),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: GameTheme.successGradient,
                shape: BoxShape.circle,
                boxShadow: GameTheme.glowShadow(GameTheme.successColor),
              ),
              child: Center(
                child: Text(
                  isFailed
                      ? '败'
                      : '${(_correctCount / widget.questions.length * 100).toInt()}%',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isFailed
                  ? '连续答错两题，闯关中止'
                  : '答对 ${_correctCount} / ${widget.questions.length} 题',
              style: const TextStyle(
                fontSize: 18,
                color: GameTheme.textSecondary,
              ),
            ),
            if (widget.isStageMode && widget.stageNumber != null) ...[
              const SizedBox(height: 6),
              Text(
                '第$widget.stageNumber关完成',
                style: const TextStyle(
                  fontSize: 14,
                  color: GameTheme.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              isFailed ? '本关不计入闯关进度' : '获得 ${_correctCount * 10} XP',
              style: const TextStyle(
                fontSize: 16,
                color: GameTheme.accentColor,
              ),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: GameTheme.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 12,
                ),
              ),
              child: const Text('返回'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [GameTheme.backgroundColor, GameTheme.surfaceColor],
              ),
            ),
          ),
          Positioned(
            top: -80,
            left: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: GameTheme.accentColor.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            right: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: GameTheme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              colors: const [
                Color(0xFFD4A343),
                Color(0xFFB87333),
                Color(0xFF8A2E2E),
                Color(0xFF4F6F52),
                Color(0xFF9C6644),
              ],
              emissionFrequency: 0.05,
              numberOfParticles: 20,
              gravity: 0.3,
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: 1.0 - _controller.value * 0.1,
                        child: Opacity(
                          opacity: 1.0 - _controller.value * 0.5,
                          child: _buildQuestionCard(),
                        ),
                      );
                    },
                  ),
                ),
                if (_answered && !_isStageFailed) _buildNextButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final displayTitle = _resolveDisplayTitle();
    final stageLabel = widget.isStageMode && widget.stageNumber != null
        ? ' · 第${widget.stageNumber}关'
        : '';

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: GameTheme.cardColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '$displayTitle$stageLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: GameTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_currentIndex + 1}/${widget.questions.length}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (_currentIndex + 1) / widget.questions.length,
              backgroundColor: GameTheme.cardColor,
              valueColor: const AlwaysStoppedAnimation(GameTheme.primaryColor),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard() {
    final color = CategoryColors.getColor(_currentQuestion.category);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withOpacity(0.8), color.withOpacity(0.4)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: GameTheme.accentColor.withOpacity(0.6),
                    width: 2,
                  ),
                  boxShadow: GameTheme.glowShadow(color),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _currentQuestion.difficulty,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.95),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _currentQuestion.category,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.95),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _currentQuestion.content,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.45,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
              .animate()
              .fadeIn(duration: 300.ms)
              .slideY(begin: -0.2, end: 0, curve: Curves.easeOut),
          const SizedBox(height: 24),
          ..._buildOptions(),
          if (_answered) _buildExplanation(),
        ],
      ),
    );
  }

  List<Widget> _buildOptions() {
    final options = ['A', 'B', 'C', 'D'];
    return options.asMap().entries.map((entry) {
      final index = entry.key;
      final option = entry.value;
      final optionText = _currentQuestion.getOptionText(option);
      final isSelected = _selectedAnswer == option;
      final isCorrect = _currentQuestion.answer == option;
      final showResult = _answered;

      Color backgroundColor = GameTheme.cardColor;
      Color borderColor = Colors.transparent;
      Color textColor = Colors.white;

      if (showResult) {
        if (isCorrect) {
          backgroundColor = GameTheme.successColor;
          borderColor = GameTheme.successColor;
        } else if (isSelected && !isCorrect) {
          backgroundColor = GameTheme.errorColor;
          borderColor = GameTheme.errorColor;
        }
      } else if (isSelected) {
        backgroundColor = GameTheme.primaryColor;
        borderColor = GameTheme.primaryColor;
      }

      return GestureDetector(
            onTap: _answered ? null : () => _selectAnswer(option),
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor, width: 2),
                boxShadow: isSelected || (showResult && isCorrect)
                    ? GameTheme.glowShadow(borderColor)
                    : null,
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        option,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      optionText,
                      style: TextStyle(fontSize: 16, color: textColor),
                    ),
                  ),
                  if (showResult && isCorrect)
                    const Icon(
                      Icons.check_circle,
                      color: Colors.white,
                      size: 24,
                    )
                  else if (showResult && isSelected && !isCorrect)
                    const Icon(Icons.cancel, color: Colors.white, size: 24),
                ],
              ),
            ),
          )
          .animate()
          .fadeIn(
            duration: 300.ms,
            delay: Duration(milliseconds: index * 100),
          )
          .slideX(begin: 0.2, end: 0);
    }).toList();
  }

  Widget _buildExplanation() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: GameTheme.cardGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _selectedAnswer == _currentQuestion.answer
              ? GameTheme.successColor
              : GameTheme.errorColor,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _selectedAnswer == _currentQuestion.answer
                    ? Icons.lightbulb
                    : Icons.info,
                color: _selectedAnswer == _currentQuestion.answer
                    ? GameTheme.successColor
                    : GameTheme.errorColor,
              ),
              const SizedBox(width: 8),
              Text(
                '答案解析',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _currentQuestion.explanation,
            style: const TextStyle(
              fontSize: 14,
              color: GameTheme.textSecondary,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildNextButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: ElevatedButton(
        onPressed: _nextQuestion,
        style: ElevatedButton.styleFrom(
          backgroundColor: GameTheme.primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _currentIndex == widget.questions.length - 1 ? '结算本关' : '继续闯关',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward, color: Colors.white),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.2, end: 0);
  }
}
