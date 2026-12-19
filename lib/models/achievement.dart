// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

/// 18 · achievements/{achievementId}
class Achievement {
  const Achievement({
    required this.key,
    required this.name,
    required this.description,
    required this.conditionType,
    this.conditionValue = 1,
    this.conditionRoleId,
    this.xpReward = 0,
    required this.iconAsset,
    this.isActive = true,
  });

  final String key;
  final String name;
  final String description;
  final AchievementCondition conditionType;
  final int conditionValue;
  final String? conditionRoleId;
  final int xpReward;
  final String iconAsset;
  final bool isActive;

  factory Achievement.fromMap(Map<String, dynamic> map, String id) => Achievement(
        key: map['key'] as String? ?? id,
        name: map['name'] as String? ?? '',
        description: map['description'] as String? ?? '',
        conditionType: AchievementCondition.fromValue(map['conditionType'] as String?),
        conditionValue: (map['conditionValue'] as num?)?.toInt() ?? 1,
        conditionRoleId: map['conditionRoleId'] as String?,
        xpReward: (map['xpReward'] as num?)?.toInt() ?? 0,
        iconAsset: map['iconAsset'] as String? ?? '',
        isActive: map['isActive'] as bool? ?? true,
      );

  factory Achievement.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Achievement.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'key': key,
        'name': name,
        'description': description,
        'conditionType': conditionType.value,
        'conditionValue': conditionValue,
        'conditionRoleId': conditionRoleId,
        'xpReward': xpReward,
        'iconAsset': iconAsset,
        'isActive': isActive,
      };

  Achievement copyWith({
    String? key,
    String? name,
    String? description,
    AchievementCondition? conditionType,
    int? conditionValue,
    String? conditionRoleId,
    int? xpReward,
    String? iconAsset,
    bool? isActive,
  }) =>
      Achievement(
        key: key ?? this.key,
        name: name ?? this.name,
        description: description ?? this.description,
        conditionType: conditionType ?? this.conditionType,
        conditionValue: conditionValue ?? this.conditionValue,
        conditionRoleId: conditionRoleId ?? this.conditionRoleId,
        xpReward: xpReward ?? this.xpReward,
        iconAsset: iconAsset ?? this.iconAsset,
        isActive: isActive ?? this.isActive,
      );
}
