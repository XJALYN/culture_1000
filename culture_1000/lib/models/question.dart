class Question {
  final String id;
  final String content;
  final String answer;
  final String options;
  final String type;
  final String difficulty;
  final String category;
  final String explanation;

  Question({
    required this.id,
    required this.content,
    required this.answer,
    required this.options,
    required this.type,
    required this.difficulty,
    required this.category,
    required this.explanation,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      content: json['content'],
      answer: json['answer'],
      options: json['options'],
      type: json['type'],
      difficulty: json['difficulty'],
      category: json['category'],
      explanation: json['explanation'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'answer': answer,
      'options': options,
      'type': type,
      'difficulty': difficulty,
      'category': category,
      'explanation': explanation,
    };
  }

  List<String> get optionList {
    return options.split(RegExp(r'\s+[A-D]\.'));
  }

  String getOptionText(String option) {
    final regex = RegExp('$option\\.\\s*([^A-D]+)');
    final match = regex.firstMatch(options);
    return match?.group(1)?.trim() ?? '';
  }
}
