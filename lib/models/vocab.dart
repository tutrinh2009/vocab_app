class VocabModel {
  final int id;
  final String word;
  final String phonetic;
  final String partOfSpeech;
  final String meaning;      // Nghĩa tiếng Việt
  final String example;      // Câu ví dụ tiếng Anh
  final String viExample;    // Dịch ví dụ tiếng Việt
  final List<String> tags;
  final String category;     // Chủ đề: Cơ bản, TOEIC, IELTS, Công nghệ, Giao tiếp
  final String level;        // Level: A1-A2, B1-B2, C1-C2
  bool isLearned;
  bool isBookmarked;

  VocabModel({
    required this.id,
    required this.word,
    required this.phonetic,
    required this.partOfSpeech,
    required this.meaning,
    required this.example,
    required this.viExample,
    required this.tags,
    required this.category,
    required this.level,
    this.isLearned = false,
    this.isBookmarked = false,
  });

  factory VocabModel.fromJson(Map<String, dynamic> json) {
    return VocabModel(
      id: json['id'] ?? 0,
      word: json['word'] ?? '',
      phonetic: json['phonetic'] ?? '',
      partOfSpeech: json['partOfSpeech'] ?? '',
      meaning: json['meaning'] ?? '',
      example: json['example'] ?? '',
      viExample: json['viExample'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      category: json['category'] ?? 'Cơ bản',
      level: json['level'] ?? 'A1-A2',
      isLearned: json['isLearned'] ?? false,
      isBookmarked: json['isBookmarked'] ?? false,
    );
  }
}