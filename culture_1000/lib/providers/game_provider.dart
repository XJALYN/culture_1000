import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/question.dart';
import '../models/user_progress.dart';

class GameProvider extends ChangeNotifier {
  final Map<String, List<Question>> _questionsByCategory = {};
  List<String> _categories = [];
  UserProgress _userProgress = UserProgress();
  bool _isLoading = true;
  final Set<String> _loadedCategories = {};

  Map<String, List<Question>> get questionsByCategory => _questionsByCategory;
  List<String> get categories => _categories;
  UserProgress get userProgress => _userProgress;
  bool get isLoading => _isLoading;

  List<Question> get allQuestions {
    return _questionsByCategory.values.expand((list) => list).toList();
  }

  List<Question> get wrongQuestionsList {
    return allQuestions
        .where((q) => _userProgress.wrongQuestions.contains(q.id))
        .toList();
  }

  Future<void> initialize() async {
    _categories = [
      '历史常识',
      '文学艺术',
      '民俗节庆',
      '思想哲学',
      '建筑文物',
      '饮食文化',
      '传统医学',
      '书画艺术',
    ];

    await _loadProgress();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadCategory(String category) async {
    if (_loadedCategories.contains(category)) return;

    try {
      final filename = 'lib/data/$category.json';
      final jsonData = await rootBundle.loadString(filename);
      final List<dynamic> data = json.decode(jsonData);
      _questionsByCategory[category] = data
          .map((json) => Question.fromJson(json))
          .toList();
      _loadedCategories.add(category);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading category $category: $e');
    }
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final progressJson = prefs.getString('user_progress');
    if (progressJson != null) {
      _userProgress = UserProgress.fromJson(json.decode(progressJson));
    }
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_progress', json.encode(_userProgress.toJson()));
  }

  void recordAnswer(
    Question question,
    String selectedAnswer, {
    bool countCategoryProgress = true,
  }) {
    final isCorrect = selectedAnswer == question.answer;
    _userProgress.recordAnswer(
      isCorrect,
      question.id,
      question.category,
      countCategoryProgress: countCategoryProgress,
    );

    if (isCorrect && !_userProgress.collectedCards.contains(question.id)) {
      if (_userProgress.totalAnswered % 10 == 0) {
        _userProgress.collectedCards.add(question.id);
      }
    }

    _saveProgress();
    notifyListeners();
  }

  void unlockCategory(String category) {
    _userProgress.unlockedCategories.add(category);
    _saveProgress();
    notifyListeners();
  }

  Future<List<Question>> getStageQuestions(
    String category, {
    int stageSize = 10,
  }) async {
    await loadCategory(category);
    final categoryQuestions = List<Question>.from(_questionsByCategory[category] ?? []);
    if (categoryQuestions.isEmpty) return [];

    final startIndex = getCategoryProgress(category);
    if (startIndex >= categoryQuestions.length) return [];

    final endIndex = (startIndex + stageSize).clamp(0, categoryQuestions.length);
    return categoryQuestions.sublist(startIndex, endIndex);
  }

  int getCurrentStage(String category, {int stageSize = 10}) {
    final answered = getCategoryProgress(category);
    return (answered ~/ stageSize) + 1;
  }

  int getTotalStages(String category, {int stageSize = 10}) {
    final totalQuestions = (_questionsByCategory[category] ?? []).length;
    if (totalQuestions == 0) return 0;
    return ((totalQuestions + stageSize - 1) ~/ stageSize);
  }

  Future<void> completeStage(String category, int answeredCount) async {
    await loadCategory(category);
    final current = getCategoryProgress(category);
    final total = (_questionsByCategory[category] ?? []).length;
    final next = (current + answeredCount).clamp(0, total);
    _userProgress.categoryProgress[category] = next;
    await _saveProgress();
    notifyListeners();
  }

  Future<List<Question>> getDailyChallenge() async {
    for (var category in _categories) {
      await loadCategory(category);
    }
    final all = List<Question>.from(allQuestions);
    all.shuffle();
    return all.take(10).toList();
  }

  int getCategoryProgress(String category) {
    return _userProgress.categoryProgress[category] ?? 0;
  }

  double getCategoryCompletion(String category) {
    if (!_loadedCategories.contains(category)) {
      loadCategory(category);
      return 0.0;
    }
    final total = (_questionsByCategory[category] ?? []).length;
    if (total == 0) return 0;
    final answered = getCategoryProgress(category);
    return answered / total;
  }

  bool isCategoryUnlocked(String category, bool hasUnlockAllPurchase) {
    if (hasUnlockAllPurchase) return true;
    return _userProgress.unlockedCategories.contains(category);
  }

  void unlockAllCategories() {
    for (var category in _categories) {
      _userProgress.unlockedCategories.add(category);
    }
    _saveProgress();
    notifyListeners();
  }

  Future<void> resetProgress() async {
    _userProgress = UserProgress();
    await _saveProgress();
    notifyListeners();
  }
}
