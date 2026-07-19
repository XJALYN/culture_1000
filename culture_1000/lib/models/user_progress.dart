class UserProgress {
  int level;
  int experience;
  int totalAnswered;
  int correctAnswers;
  int streak;
  DateTime lastAnswerDate;
  Set<String> unlockedCategories;
  Set<String> collectedCards;
  Set<String> wrongQuestions;
  Map<String, int> categoryProgress;

  UserProgress({
    this.level = 1,
    this.experience = 0,
    this.totalAnswered = 0,
    this.correctAnswers = 0,
    this.streak = 0,
    DateTime? lastAnswerDate,
    Set<String>? unlockedCategories,
    Set<String>? collectedCards,
    Set<String>? wrongQuestions,
    Map<String, int>? categoryProgress,
  }) : lastAnswerDate = lastAnswerDate ?? DateTime.now(),
       unlockedCategories = unlockedCategories ?? {'历史常识'},
       collectedCards = collectedCards ?? {},
       wrongQuestions = wrongQuestions ?? {},
       categoryProgress = categoryProgress ?? {};

  double get accuracy {
    if (totalAnswered == 0) return 0;
    return correctAnswers / totalAnswered;
  }

  int get experienceToNextLevel {
    return level * 100;
  }

  double get levelProgress {
    return experience / experienceToNextLevel;
  }

  void addExperience(int xp) {
    experience += xp;
    while (experience >= experienceToNextLevel) {
      experience -= experienceToNextLevel;
      level++;
    }
  }

  void recordAnswer(
    bool isCorrect,
    String questionId,
    String category, {
    bool countCategoryProgress = true,
  }) {
    totalAnswered++;
    if (isCorrect) {
      correctAnswers++;
      wrongQuestions.remove(questionId);
      addExperience(10);
    } else {
      wrongQuestions.add(questionId);
    }

    if (countCategoryProgress) {
      categoryProgress[category] = (categoryProgress[category] ?? 0) + 1;
    }
    _updateStreak();
  }

  void _updateStreak() {
    final now = DateTime.now();
    final lastAnswer = DateTime(
      lastAnswerDate.year,
      lastAnswerDate.month,
      lastAnswerDate.day,
    );
    final today = DateTime(now.year, now.month, now.day);

    if (today.difference(lastAnswer).inDays == 1) {
      streak++;
    } else if (today.difference(lastAnswer).inDays > 1) {
      streak = 1;
    }

    lastAnswerDate = now;
  }

  Map<String, dynamic> toJson() {
    return {
      'level': level,
      'experience': experience,
      'totalAnswered': totalAnswered,
      'correctAnswers': correctAnswers,
      'streak': streak,
      'lastAnswerDate': lastAnswerDate.toIso8601String(),
      'unlockedCategories': unlockedCategories.toList(),
      'collectedCards': collectedCards.toList(),
      'wrongQuestions': wrongQuestions.toList(),
      'categoryProgress': categoryProgress,
    };
  }

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    return UserProgress(
      level: json['level'] ?? 1,
      experience: json['experience'] ?? 0,
      totalAnswered: json['totalAnswered'] ?? 0,
      correctAnswers: json['correctAnswers'] ?? 0,
      streak: json['streak'] ?? 0,
      lastAnswerDate: json['lastAnswerDate'] != null
          ? DateTime.parse(json['lastAnswerDate'])
          : null,
      unlockedCategories: json['unlockedCategories'] != null
          ? Set<String>.from(json['unlockedCategories'])
          : null,
      collectedCards: json['collectedCards'] != null
          ? Set<String>.from(json['collectedCards'])
          : null,
      wrongQuestions: json['wrongQuestions'] != null
          ? Set<String>.from(json['wrongQuestions'])
          : null,
      categoryProgress: json['categoryProgress'] != null
          ? Map<String, int>.from(json['categoryProgress'])
          : null,
    );
  }
}
