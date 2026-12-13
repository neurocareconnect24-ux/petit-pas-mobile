import 'package:flutter/material.dart';
import 'child.dart';

enum Domain { motorGross, motorFine, language, socialPersonal, cognitive }

Domain domainFromId(String id) => Domain.values.firstWhere((d) => d.id == id);

extension DomainExtension on Domain {
  String get id {
    switch (this) {
      case Domain.motorGross:
        return 'motor_gross';
      case Domain.motorFine:
        return 'motor_fine';
      case Domain.language:
        return 'language';
      case Domain.socialPersonal:
        return 'social_personal';
      case Domain.cognitive:
        return 'cognitive';
    }
  }

  String getTitle(Language lang) {
    switch (this) {
      case Domain.motorGross:
        return lang == Language.fon
            ? 'Nukún yiyi kpo afɔ yiyi kpo'
            : lang == Language.yoruba
                ? 'Mọ́tò Gbogbogbo'
                : 'Motricité globale';
      case Domain.motorFine:
        return lang == Language.fon
            ? 'Alɔ zɔ́'
            : lang == Language.yoruba
                ? 'Mọ́tò Kekere'
                : 'Motricité fine';
      case Domain.language:
        return lang == Language.fon
            ? 'Xó ɖìɖɔ kpo toɖíɖó kpo'
            : lang == Language.yoruba
                ? 'Èdè àti Ìbánisọ̀rọ̀'
                : 'Langage & Communication';
      case Domain.socialPersonal:
        return lang == Language.fon
            ? 'GBɛtɔ́ kpo gbɛ̀tɔ́ kpo nɔ̀'
            : lang == Language.yoruba
                ? 'Àwùjọ àti Ara ẹni'
                : 'Social & Personnel';
      case Domain.cognitive:
        return 'Cognition';
    }
  }

  Color get color {
    switch (this) {
      case Domain.motorGross:
        return const Color(0xFF2B7BB9); // Bleu du logo
      case Domain.motorFine:
        return const Color(0xFF2DAA73); // Vert du logo
      case Domain.language:
        return const Color(0xFFE87E24); // Orange du logo
      case Domain.socialPersonal:
        return const Color(0xFFD94F70); // Corail chaleureux
      case Domain.cognitive:
        return const Color(0xFF7B5EA7); // Violet doux
    }
  }

  Color get lightColor {
    switch (this) {
      case Domain.motorGross:
        return const Color(0xFFE6F2FC);
      case Domain.motorFine:
        return const Color(0xFFE6F7EF);
      case Domain.language:
        return const Color(0xFFFFF1E3);
      case Domain.socialPersonal:
        return const Color(0xFFFDECEF);
      case Domain.cognitive:
        return const Color(0xFFF1ECF9);
    }
  }

  IconData get icon {
    switch (this) {
      case Domain.motorGross:
        return Icons.directions_run_rounded;
      case Domain.motorFine:
        return Icons.pan_tool_alt_rounded;
      case Domain.language:
        return Icons.chat_bubble_outline_rounded;
      case Domain.socialPersonal:
        return Icons.favorite_border_rounded;
      case Domain.cognitive:
        return Icons.psychology_outlined;
    }
  }
}

enum MilestoneStatus { achieved, emerging, notYet, unknown }

bool isToFollow(MilestoneStatus? s) => s == MilestoneStatus.notYet || s == MilestoneStatus.emerging;

Map<Language, String> localizedFromJson(Map<String, dynamic>? json) => {
      if (json != null)
        for (final l in Language.values)
          if (json[l.code] != null) l: json[l.code] as String,
    };

class Milestone {
  final String id;
  final String ageBracket;
  final Domain domain;
  final Map<Language, String> text;
  final Map<Language, String>? description;
  final bool isWatchItem;
  final Map<Language, String>? guidance;

  Milestone({
    required this.id,
    required this.ageBracket,
    required this.domain,
    required this.text,
    this.description,
    this.isWatchItem = false,
    this.guidance,
  });

  factory Milestone.fromJson(Map<String, dynamic> json) {
    return Milestone(
      id: json['id'] as String,
      ageBracket: json['ageBracket'] as String,
      domain: domainFromId(json['domain'] as String),
      isWatchItem: json['isWatchItem'] as bool? ?? false,
      text: localizedFromJson(json['text'] as Map<String, dynamic>?),
      guidance: localizedFromJson(json['guidance'] as Map<String, dynamic>?),
    );
  }
}

class MilestoneRecord {
  final String childId;
  final String milestoneId;
  final MilestoneStatus status;
  final DateTime updatedAt;
  final String? note;

  MilestoneRecord({
    required this.childId,
    required this.milestoneId,
    required this.status,
    DateTime? updatedAt,
    this.note,
  }) : updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'childId': childId,
        'milestoneId': milestoneId,
        'status': status.name,
        'updatedAt': updatedAt.toIso8601String(),
        'note': note,
      };

  factory MilestoneRecord.fromJson(Map<String, dynamic> json) {
    return MilestoneRecord(
      childId: json['childId'] ?? '',
      milestoneId: json['milestoneId'] ?? '',
      status: MilestoneStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => MilestoneStatus.unknown,
      ),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
      note: json['note'],
    );
  }
}
