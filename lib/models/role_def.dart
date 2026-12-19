// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';

/// 2 · roles/{roleId}
class RoleDef {
  const RoleDef({
    required this.key,
    required this.name,
    required this.description,
    this.permissions = const [],
    required this.priority,
    this.isSystem = true,
  });

  final String key;
  final String name;
  final String description;
  final List<String> permissions;
  final int priority;
  final bool isSystem;

  factory RoleDef.fromMap(Map<String, dynamic> map, String id) => RoleDef(
        key: map['key'] as String? ?? id,
        name: map['name'] as String? ?? '',
        description: map['description'] as String? ?? '',
        permissions: List<String>.from(map['permissions'] as List? ?? const []),
        priority: (map['priority'] as num?)?.toInt() ?? 0,
        isSystem: map['isSystem'] as bool? ?? true,
      );

  factory RoleDef.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      RoleDef.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'key': key,
        'name': name,
        'description': description,
        'permissions': permissions,
        'priority': priority,
        'isSystem': isSystem,
      };

  RoleDef copyWith({
    String? key,
    String? name,
    String? description,
    List<String>? permissions,
    int? priority,
    bool? isSystem,
  }) =>
      RoleDef(
        key: key ?? this.key,
        name: name ?? this.name,
        description: description ?? this.description,
        permissions: permissions ?? this.permissions,
        priority: priority ?? this.priority,
        isSystem: isSystem ?? this.isSystem,
      );
}
