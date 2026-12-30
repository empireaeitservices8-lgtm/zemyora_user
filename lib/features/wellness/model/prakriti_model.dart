/// A single selectable option inside a Prakriti questionnaire question.
class PrakritiOptionModel {
  final int id;
  final String text;

  const PrakritiOptionModel({
    required this.id,
    required this.text,
  });

  factory PrakritiOptionModel.fromJson(Map<String, dynamic> json) {
    return PrakritiOptionModel(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      text: (json['text'] ?? '').toString().trim(),
    );
  }
}

/// A single question in the Prakriti questionnaire.
class PrakritiQuestionModel {
  final int id;
  final int order;
  final String category;
  final String text;
  final List<PrakritiOptionModel> options;

  const PrakritiQuestionModel({
    required this.id,
    required this.order,
    this.category = '',
    required this.text,
    this.options = const [],
  });

  factory PrakritiQuestionModel.fromJson(Map<String, dynamic> json) {
    final optsRaw = json['options'];
    final opts = optsRaw is List
        ? optsRaw
            .whereType<Map>()
            .map(
              (e) =>
                  PrakritiOptionModel.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList()
        : const <PrakritiOptionModel>[];

    return PrakritiQuestionModel(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      order: int.tryParse('${json['order'] ?? 0}') ?? 0,
      category: (json['category'] ?? '').toString(),
      text: (json['text'] ?? '').toString().trim(),
      options: opts,
    );
  }
}

/// Response model for GET /api/v1/health-records/prakriti/questionnaire/.
class PrakritiQuestionnaireModel {
  final int id;
  final String version;
  final String title;
  final String description;
  final List<PrakritiQuestionModel> questions;

  const PrakritiQuestionnaireModel({
    this.id = 0,
    this.version = '',
    this.title = 'Discover your Prakriti',
    this.description = 'Choose one answer for each question.',
    this.questions = const [],
  });

  factory PrakritiQuestionnaireModel.fromJson(Map<String, dynamic> json) {
    final qRaw = json['questions'];
    final questions = qRaw is List
        ? qRaw
            .whereType<Map>()
            .map(
              (e) =>
                  PrakritiQuestionModel.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList()
        : const <PrakritiQuestionModel>[];
    questions.sort((a, b) => a.order.compareTo(b.order));

    return PrakritiQuestionnaireModel(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      version: (json['version'] ?? '').toString(),
      title: (json['title'] ?? 'Discover your Prakriti').toString(),
      description:
          (json['description'] ?? 'Choose one answer for each question.')
              .toString(),
      questions: questions,
    );
  }
}

/// Response model for POST /api/v1/health-records/prakriti/assessments/.
class PrakritiAssessmentResultModel {
  final String id;
  final String primaryDosha;
  final String secondaryDosha;
  final String dominantPrakriti;
  final String summary;
  final String? createdAt;

  const PrakritiAssessmentResultModel({
    this.id = '',
    this.primaryDosha = '',
    this.secondaryDosha = '',
    this.dominantPrakriti = '',
    this.summary = '',
    this.createdAt,
  });

  static String _formatDosha(String raw) {
    final v = raw.trim();
    if (v.isEmpty) return '';
    return v
        .replaceAll('_', '–')
        .replaceAll('-', '–')
        .split('–')
        .map((part) {
          final p = part.trim();
          if (p.isEmpty) return '';
          return '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}';
        })
        .where((p) => p.isNotEmpty)
        .join('–');
  }

  String get displayPrakriti {
    if (dominantPrakriti.isNotEmpty) {
      return _formatDosha(dominantPrakriti);
    }
    final primary = _formatDosha(primaryDosha);
    final secondary = _formatDosha(secondaryDosha);
    if (primary.isNotEmpty && secondary.isNotEmpty && primary != secondary) {
      return '$primary–$secondary';
    }
    if (primary.isNotEmpty) return primary;
    return 'Vata–Pitta';
  }

  factory PrakritiAssessmentResultModel.fromJson(Map<String, dynamic> json) {
    return PrakritiAssessmentResultModel(
      id: (json['id'] ?? '').toString(),
      primaryDosha:
          (json['primary_dosha'] ?? json['dominant_dosha'] ?? '').toString(),
      secondaryDosha: (json['secondary_dosha'] ?? '').toString(),
      dominantPrakriti: (json['result_label'] ??
              json['prakriti_type'] ??
              json['dominant_prakriti'] ??
              json['constitution'] ??
              '')
          .toString(),
      summary: (json['summary'] ?? json['description'] ?? json['notes'] ?? '')
          .toString()
          .trim(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
