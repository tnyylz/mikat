import 'package:flutter/foundation.dart';

/// Top-level category for offline worship guides.
enum LearnCategory {
  wudu,
  prayer;

  static LearnCategory fromJson(String? raw) {
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return LearnCategory.prayer;
  }
}

/// Single step in an offline wudu or prayer guide.
@immutable
class LearnGuideStep {
  const LearnGuideStep({
    required this.stepNumber,
    required this.titleTr,
    required this.titleEn,
    this.subtitleTr = '',
    this.subtitleEn = '',
    this.arabicText = '',
    this.transliteration = '',
    this.meaningTr = '',
    this.meaningEn = '',
    this.instructionTr = '',
    this.instructionEn = '',
    this.tagsTr = const [],
    this.tagsEn = const [],
  });

  final int stepNumber;
  final String titleTr;
  final String titleEn;
  final String subtitleTr;
  final String subtitleEn;
  final String arabicText;
  final String transliteration;
  final String meaningTr;
  final String meaningEn;
  final String instructionTr;
  final String instructionEn;
  final List<String> tagsTr;
  final List<String> tagsEn;

  String titleForLocale(String localeCode) =>
      localeCode == 'tr' ? titleTr : titleEn;

  String subtitleForLocale(String localeCode) =>
      localeCode == 'tr' ? subtitleTr : subtitleEn;

  String meaningForLocale(String localeCode) =>
      localeCode == 'tr' ? meaningTr : meaningEn;

  String instructionForLocale(String localeCode) =>
      localeCode == 'tr' ? instructionTr : instructionEn;

  List<String> tagsForLocale(String localeCode) =>
      localeCode == 'tr' ? tagsTr : tagsEn;

  factory LearnGuideStep.fromJson(Map<String, dynamic> json) {
    return LearnGuideStep(
      stepNumber: (json['stepNumber'] as num?)?.toInt() ?? 1,
      titleTr: (json['titleTr'] as String?) ?? '',
      titleEn: (json['titleEn'] as String?) ?? '',
      subtitleTr: (json['subtitleTr'] as String?) ?? '',
      subtitleEn: (json['subtitleEn'] as String?) ?? '',
      arabicText: (json['arabicText'] as String?) ?? '',
      transliteration: (json['transliteration'] as String?) ?? '',
      meaningTr: (json['meaningTr'] as String?) ?? '',
      meaningEn: (json['meaningEn'] as String?) ?? '',
      instructionTr: (json['instructionTr'] as String?) ?? '',
      instructionEn: (json['instructionEn'] as String?) ?? '',
      tagsTr: ((json['tagsTr'] as List<dynamic>?) ?? const <dynamic>[])
          .map((e) => e.toString())
          .toList(growable: false),
      tagsEn: ((json['tagsEn'] as List<dynamic>?) ?? const <dynamic>[])
          .map((e) => e.toString())
          .toList(growable: false),
    );
  }
}

/// Collection of ordered guide steps (e.g., Wudu, Fajr Prayer) with source info.
@immutable
class LearnGuide {
  const LearnGuide({
    required this.id,
    required this.category,
    required this.titleTr,
    required this.titleEn,
    required this.sourceTr,
    required this.sourceEn,
    required this.steps,
  });

  final String id;
  final LearnCategory category;
  final String titleTr;
  final String titleEn;
  final String sourceTr;
  final String sourceEn;
  final List<LearnGuideStep> steps;

  String titleForLocale(String localeCode) =>
      localeCode == 'tr' ? titleTr : titleEn;

  String sourceForLocale(String localeCode) =>
      localeCode == 'tr' ? sourceTr : sourceEn;

  factory LearnGuide.fromJson(Map<String, dynamic> json) {
    final rawSteps = (json['steps'] as List<dynamic>?) ?? const <dynamic>[];
    return LearnGuide(
      id: (json['id'] as String?) ?? '',
      category: LearnCategory.fromJson(json['category'] as String?),
      titleTr: (json['titleTr'] as String?) ?? '',
      titleEn: (json['titleEn'] as String?) ?? '',
      sourceTr: (json['sourceTr'] as String?) ?? '',
      sourceEn: (json['sourceEn'] as String?) ?? '',
      steps: rawSteps
          .map((e) => LearnGuideStep.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}
