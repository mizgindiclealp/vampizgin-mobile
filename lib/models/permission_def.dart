// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py
// Şema kaynağı: docs/04-database-design.md
import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

/// 3 · permissions/{permissionId}
class PermissionDef {
  const PermissionDef({
    required this.key,
    required this.module,
    required this.action,
    required this.description,
  });

  final String key;
  final String module;
  final PermissionAction action;
  final String description;

  factory PermissionDef.fromMap(Map<String, dynamic> map, String id) => PermissionDef(
        key: map['key'] as String? ?? id,
        module: map['module'] as String? ?? '',
        action: PermissionAction.fromValue(map['action'] as String?),
        description: map['description'] as String? ?? '',
      );

  factory PermissionDef.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      PermissionDef.fromMap(doc.data() ?? const {}, doc.id);

  Map<String, dynamic> toMap() => {
        'key': key,
        'module': module,
        'action': action.value,
        'description': description,
      };

  PermissionDef copyWith({
    String? key,
    String? module,
    PermissionAction? action,
    String? description,
  }) =>
      PermissionDef(
        key: key ?? this.key,
        module: module ?? this.module,
        action: action ?? this.action,
        description: description ?? this.description,
      );
}
