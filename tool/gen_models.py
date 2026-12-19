#!/usr/bin/env python3
"""
Vampizgin model üretici.

docs/04-database-design.md'deki şemayı Dart modellerine dönüştürür.
freezed/build_runner yerine bu betik kullanılır (karar: docs/03-technical-architecture.md §4).

Kullanım (repo kökünde):
    python tool/gen_models.py

Üretilenler:
    lib/models/enums.dart
    lib/models/<model>.dart        (25 koleksiyon + 2 gömülü tip)
    lib/models/models.dart         (barrel)
    test/models/models_test.dart   (toMap/fromMap gidiş-dönüş testleri)

Alan tipi kısaltmaları:
    S / S?   String          I / I?   int           D / D?  double
    B        bool            T / T?   Timestamp↔DateTime
    TS       sunucu zamanı (modelde DateTime?, null ise FieldValue.serverTimestamp() yazılır)
    LS       List<String>    LM       List<Map<String, dynamic>>
    M        Map<String, dynamic>      MI   Map<String, int>
    E:Ad / E?:Ad   enum      O:Ad   gömülü nesne
"""
from __future__ import annotations

import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

HEADER = "// ÜRETİLMİŞ DOSYA – elle düzenlemeyin. Değişiklik için: python tool/gen_models.py\n// Şema kaynağı: docs/04-database-design.md\n"

# ───────────────────────── Enumlar ─────────────────────────
# (Dart adı, [firestore değerleri], varsayılan)
ENUMS = [
    ("SystemRole", ["admin", "designer", "moderator", "player", "spectator"], "player"),
    ("UserStatus", ["active", "warned", "suspended"], "active"),
    ("Team", ["village", "vampire", "neutral"], "village"),
    ("WinCondition", ["team", "voted_out"], "team"),
    ("NightActionType", ["bite", "protect", "inspect", "dig", "herald_note", "hunter_shot"], "bite"),
    ("PermissionAction", ["create", "read", "update", "delete", "manage"], "read"),
    ("RoomStatus", ["open", "in_game", "closed"], "open"),
    ("GameStatus", ["active", "paused", "finished", "abandoned"], "active"),
    ("GamePhase", ["role_reveal", "night", "morning", "day", "voting", "mvp_voting", "finished"], "role_reveal"),
    ("WinnerTeam", ["village", "vampire", "jester"], "village"),
    ("DeathCause", ["bitten", "voted", "hunter", "left"], "bitten"),
    ("GameEventType", ["game_started", "mizgin", "herald_note", "death", "saved", "vote_result", "hunter_shot", "game_over"], "mizgin"),
    ("ChatChannel", ["public", "vampire", "dead"], "public"),
    ("AwardRule", ["participation", "win_as_vampire", "win_as_village", "sneakiest_vampire", "doctor_save",
                   "seer_found_vampire", "hunter_took_vampire", "mvp", "survivor_all_nights", "jester_win",
                   "herald_hit", "lord_fooled_seer", "lucky_drop"], "participation"),
    ("AchievementCondition", ["games_played", "wins", "wins_as_role", "set_complete", "mvp_count"], "games_played"),
    ("SeasonStatus", ["upcoming", "active", "ended"], "upcoming"),
    ("FriendshipStatus", ["pending", "accepted", "rejected"], "pending"),
    ("NotificationType", ["friend_request", "room_invite", "new_card", "achievement", "moderation", "system"], "system"),
    ("ReportReason", ["cheating", "abuse", "inappropriate_name", "other"], "other"),
    ("ReportStatus", ["open", "in_review", "resolved", "dismissed"], "open"),
    ("ModerationActionType", ["warn", "suspend", "unsuspend", "role_change"], "warn"),
]
# Rarity, renkleriyle birlikte lib/core/theme/app_colors.dart içinde tanımlı (value/fromValue sağlar).
EXTERNAL_ENUMS = {"Rarity": ("../core/theme/app_colors.dart", ["common", "rare", "epic", "legendary"])}

# ───────────────────────── Modeller ─────────────────────────
# (Sınıf adı, dosya, koleksiyon no / açıklama, id alanı (dokümanda da saklanan) veya None, alanlar)
# alan: (ad, tip, varsayılan-dart-ifadesi | None)
EMBEDDED = [
    ("UserSettings", "user_settings", "users.settings (gömülü)", None, [
        ("theme", "S", "'dark'"),
        ("sound", "B", "true"),
        ("vibration", "B", "true"),
    ]),
    ("RoomSettings", "room_settings", "rooms.settings / games.settings (gömülü)", None, [
        ("maxPlayers", "I", "12"),
        ("enabledRoleIds", "LS", None),
        ("nightSeconds", "I", "60"),
        ("daySeconds", "I", "180"),
        ("voteSeconds", "I", "60"),
        ("revealRoleOnDeath", "B", "false"),
        ("vampireChat", "B", "true"),
    ]),
]

MODELS = [
    ("AppUser", "app_user", "1 · users/{uid}", "uid", [
        ("uid", "S", None), ("email", "S", None), ("username", "S", None), ("displayName", "S", None),
        ("avatarId", "S", "'avatar_1'"), ("bio", "S?", None), ("role", "E:SystemRole", None),
        ("status", "E:UserStatus", None), ("suspendedUntil", "T?", None), ("showcaseCardId", "S?", None),
        ("settings", "O:UserSettings", None), ("createdAt", "TS", None), ("updatedAt", "TS", None),
    ]),
    ("RoleDef", "role_def", "2 · roles/{roleId}", "key", [
        ("key", "S", None), ("name", "S", None), ("description", "S", None), ("permissions", "LS", None),
        ("priority", "I", None), ("isSystem", "B", "true"),
    ]),
    ("PermissionDef", "permission_def", "3 · permissions/{permissionId}", "key", [
        ("key", "S", None), ("module", "S", None), ("action", "E:PermissionAction", None), ("description", "S", None),
    ]),
    ("GameRole", "game_role", "4 · game_roles/{gameRoleId}", "key", [
        ("key", "S", None), ("name", "S", None), ("team", "E:Team", None), ("appearsAsTeam", "E:Team", None),
        ("winCondition", "E:WinCondition", None), ("nightAction", "E?:NightActionType", None),
        ("actionUses", "I?", None), ("displayAsRoleId", "S?", None), ("voteWeight", "I", "1"),
        ("isPublic", "B", "false"), ("description", "S", None), ("imageAsset", "S", None),
        ("minPlayers", "I", "5"), ("isActive", "B", "true"), ("createdBy", "S?", None),
        ("createdAt", "TS", None), ("updatedAt", "TS", None),
    ]),
    ("Room", "room", "5 · rooms/{roomId}", None, [
        ("code", "S", None), ("narratorId", "S", None), ("narratorName", "S", None),
        ("status", "E:RoomStatus", None), ("isPublic", "B", "false"), ("settings", "O:RoomSettings", None),
        ("memberCount", "I", "0"), ("currentGameId", "S?", None), ("createdAt", "TS", None), ("updatedAt", "TS", None),
    ]),
    ("RoomMember", "room_member", "6 · rooms/{roomId}/members/{uid}", "uid", [
        ("uid", "S", None), ("displayName", "S", None), ("avatarId", "S", None), ("isReady", "B", "false"),
        ("joinedAt", "TS", None),
    ]),
    ("Game", "game", "7 · games/{gameId}", None, [
        ("roomId", "S", None), ("narratorId", "S", None), ("status", "E:GameStatus", None),
        ("phase", "E:GamePhase", None), ("dayNumber", "I", "1"), ("phaseEndsAt", "T?", None),
        ("settings", "O:RoomSettings", None), ("playerIds", "LS", None), ("aliveIds", "LS", None),
        ("roleCounts", "MI", None), ("winnerTeam", "E?:WinnerTeam", None), ("mvpIds", "LS", None),
        ("rewardsDistributed", "B", "false"), ("seasonId", "S?", None), ("startedAt", "TS", None),
        ("finishedAt", "T?", None),
    ]),
    ("GamePlayer", "game_player", "8 · games/{gameId}/players/{uid}", "uid", [
        ("uid", "S", None), ("displayName", "S", None), ("avatarId", "S", None), ("isAlive", "B", "true"),
        ("diedOnDay", "I?", None), ("deathCause", "E?:DeathCause", None), ("revealedRoleId", "S?", None),
        ("hasSeenRole", "B", "false"), ("receivedVotesTotal", "I", "0"),
    ]),
    ("GameSecret", "game_secret", "9 · games/{gameId}/secrets/{uid} (GİZLİ)", "uid", [
        ("uid", "S", None), ("gameRoleId", "S", None), ("displayRoleId", "S", None), ("team", "E:Team", None),
        ("allies", "LS", None), ("privateResults", "LM", None), ("doctorLastProtectedId", "S?", None),
        ("doctorSelfProtectUsed", "B", "false"), ("actionUsesLeft", "I?", None), ("wasInspectedBySeer", "B", "false"),
    ]),
    ("NightAction", "night_action", "10 · games/{gameId}/night_actions/{day_uid}", None, [
        ("dayNumber", "I", None), ("actorId", "S", None), ("actionType", "E:NightActionType", None),
        ("targetId", "S", None), ("text", "S?", None), ("createdAt", "TS", None),
    ]),
    ("Vote", "vote", "11 · games/{gameId}/votes/{day_uid}", None, [
        ("dayNumber", "I", None), ("voterId", "S", None), ("targetId", "S?", None), ("weight", "I", "1"),
        ("createdAt", "TS", None),
    ]),
    ("GameEvent", "game_event", "12 · games/{gameId}/events/{eventId}", None, [
        ("dayNumber", "I", None), ("phase", "E:GamePhase", None), ("type", "E:GameEventType", None),
        ("text", "S", None), ("data", "M", None), ("createdAt", "TS", None),
    ]),
    ("ChatMessage", "chat_message", "13 · games/{gameId}/messages/{messageId}", None, [
        ("channel", "E:ChatChannel", None), ("senderId", "S", None), ("senderName", "S", None),
        ("text", "S", None), ("createdAt", "TS", None),
    ]),
    ("MvpVote", "mvp_vote", "14 · games/{gameId}/mvp_votes/{uid}", "voterId", [
        ("voterId", "S", None), ("targetId", "S", None), ("createdAt", "TS", None),
    ]),
    ("CardSet", "card_set", "15 · card_sets/{setId}", None, [
        ("name", "S", None), ("description", "S", None), ("coverAsset", "S", None), ("cardCount", "I", "0"),
        ("rewardAchievementId", "S?", None), ("isActive", "B", "true"), ("createdBy", "S?", None),
        ("createdAt", "TS", None), ("updatedAt", "TS", None),
    ]),
    ("GameCard", "game_card", "16 · cards/{cardId}", None, [
        ("name", "S", None), ("lore", "S", None), ("setId", "S", None), ("rarity", "E:Rarity", None),
        ("awardRule", "E:AwardRule", None), ("dropChance", "D?", None), ("imageAsset", "S", None),
        ("relatedGameRoleId", "S?", None), ("isActive", "B", "true"), ("createdBy", "S?", None),
        ("createdAt", "TS", None), ("updatedAt", "TS", None),
    ]),
    ("UserCard", "user_card", "17 · users/{uid}/cards/{cardId}", "cardId", [
        ("cardId", "S", None), ("count", "I", "1"), ("firstEarnedAt", "TS", None), ("lastEarnedAt", "TS", None),
        ("lastGameId", "S", None), ("isNew", "B", "true"),
    ]),
    ("Achievement", "achievement", "18 · achievements/{achievementId}", "key", [
        ("key", "S", None), ("name", "S", None), ("description", "S", None),
        ("conditionType", "E:AchievementCondition", None), ("conditionValue", "I", "1"),
        ("conditionRoleId", "S?", None), ("xpReward", "I", "0"), ("iconAsset", "S", None), ("isActive", "B", "true"),
    ]),
    ("UserAchievement", "user_achievement", "19 · users/{uid}/achievements/{achievementId}", "achievementId", [
        ("achievementId", "S", None), ("earnedAt", "TS", None), ("gameId", "S?", None),
    ]),
    ("UserStats", "user_stats", "20 · user_stats/{uid}", "uid", [
        ("uid", "S", None), ("displayName", "S", None), ("avatarId", "S", None), ("xp", "I", "0"),
        ("level", "I", "1"), ("title", "S", "'Acemi Köylü'"), ("gamesPlayed", "I", "0"), ("wins", "I", "0"),
        ("losses", "I", "0"), ("winsByRole", "MI", None), ("mvpCount", "I", "0"), ("seasonId", "S?", None),
        ("seasonXp", "I", "0"), ("seasonWins", "I", "0"), ("lastGameId", "S?", None), ("updatedAt", "TS", None),
    ]),
    ("Season", "season", "21 · seasons/{seasonId}", None, [
        ("name", "S", None), ("startsAt", "T", None), ("endsAt", "T", None), ("status", "E:SeasonStatus", None),
        ("topPlayers", "LM", None),
    ]),
    ("Friendship", "friendship", "22 · friendships/{uidA_uidB}", None, [
        ("userIds", "LS", None), ("requesterId", "S", None), ("status", "E:FriendshipStatus", None),
        ("createdAt", "TS", None), ("updatedAt", "TS", None),
    ]),
    ("AppNotification", "app_notification", "23 · users/{uid}/notifications/{notificationId}", None, [
        ("type", "E:NotificationType", None), ("title", "S", None), ("body", "S", None), ("data", "M", None),
        ("isRead", "B", "false"), ("createdAt", "TS", None),
    ]),
    ("Report", "report", "24 · reports/{reportId}", None, [
        ("reporterId", "S", None), ("reportedUserId", "S", None), ("gameId", "S?", None),
        ("reason", "E:ReportReason", None), ("description", "S", None), ("status", "E:ReportStatus", None),
        ("assignedTo", "S?", None), ("resolution", "S?", None), ("createdAt", "TS", None), ("updatedAt", "TS", None),
    ]),
    ("ModerationLog", "moderation_log", "25 · moderation_logs/{logId}", None, [
        ("actorId", "S", None), ("targetUserId", "S", None), ("action", "E:ModerationActionType", None),
        ("reason", "S", None), ("reportId", "S?", None), ("oldValue", "S?", None), ("newValue", "S?", None),
        ("createdAt", "TS", None),
    ]),
]

ENUM_DEFAULTS = {name: default for name, _, default in ENUMS}
ENUM_DEFAULTS["Rarity"] = "common"


def camel(v: str) -> str:
    parts = v.split("_")
    return parts[0] + "".join(p.capitalize() for p in parts[1:])


# ───────────────────────── Dart üretimi ─────────────────────────
def dart_type(t: str) -> str:
    if t.startswith("E?:"):
        return t[3:] + "?"
    if t.startswith("E:"):
        return t[2:]
    if t.startswith("O:"):
        return t[2:]
    return {
        "S": "String", "S?": "String?", "I": "int", "I?": "int?", "D": "double", "D?": "double?",
        "B": "bool", "T": "DateTime", "T?": "DateTime?", "TS": "DateTime?",
        "LS": "List<String>", "LM": "List<Map<String, dynamic>>", "M": "Map<String, dynamic>",
        "MI": "Map<String, int>",
    }[t]


def is_required(t: str, default) -> bool:
    if default is not None:
        return False
    if t.endswith("?") or t == "TS" or t.startswith("E?:"):
        return False
    if t in ("LS", "LM", "M", "MI"):
        return False  # boş koleksiyon varsayılanı
    if t.startswith("O:"):
        return False  # gömülü nesnenin kendi varsayılanı
    if t.startswith("E:"):
        return True
    return True


def ctor_default(t: str, default):
    if default is not None:
        return default
    if t == "LS":
        return "const []"
    if t == "LM":
        return "const []"
    if t in ("M",):
        return "const {}"
    if t == "MI":
        return "const {}"
    if t.startswith("O:"):
        return f"const {t[2:]}()"
    return None


def from_map_expr(name: str, t: str, default, id_field: str | None) -> str:
    k = f"map['{name}']"
    if name == id_field:
        return f"{k} as String? ?? id"
    fallback = default
    if t == "S":
        return f"{k} as String? ?? {fallback or chr(39) * 2}"
    if t == "S?":
        return f"{k} as String?"
    if t == "I":
        return f"({k} as num?)?.toInt() ?? {fallback or 0}"
    if t == "I?":
        return f"({k} as num?)?.toInt()"
    if t == "D":
        return f"({k} as num?)?.toDouble() ?? {fallback or 0.0}"
    if t == "D?":
        return f"({k} as num?)?.toDouble()"
    if t == "B":
        return f"{k} as bool? ?? {fallback or 'false'}"
    if t == "T":
        return f"_date({k}) ?? DateTime.fromMillisecondsSinceEpoch(0)"
    if t in ("T?", "TS"):
        return f"_date({k})"
    if t == "LS":
        return f"List<String>.from({k} as List? ?? const [])"
    if t == "LM":
        return (f"({k} as List? ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList()")
    if t == "M":
        return f"Map<String, dynamic>.from({k} as Map? ?? const {{}})"
    if t == "MI":
        return f"({k} as Map? ?? const {{}}).map((key, v) => MapEntry(key as String, (v as num).toInt()))"
    if t.startswith("E?:"):
        e = t[3:]
        return f"{k} == null ? null : {e}.fromValue({k} as String?)"
    if t.startswith("E:"):
        e = t[2:]
        return f"{e}.fromValue({k} as String?)"
    if t.startswith("O:"):
        o = t[2:]
        return f"{o}.fromMap(Map<String, dynamic>.from({k} as Map? ?? const {{}}))"
    raise ValueError(t)


def to_map_expr(name: str, t: str) -> str:
    if t in ("S", "S?", "I", "I?", "D", "D?", "B", "LS", "LM", "M", "MI"):
        return name
    if t == "T":
        return f"Timestamp.fromDate({name})"
    if t == "T?":
        return f"{name} == null ? null : Timestamp.fromDate({name}!)"
    if t == "TS":
        return f"{name} == null ? FieldValue.serverTimestamp() : Timestamp.fromDate({name}!)"
    if t.startswith("E?:"):
        return f"{name}?.value"
    if t.startswith("E:"):
        return f"{name}.value"
    if t.startswith("O:"):
        return f"{name}.toMap()"
    raise ValueError(t)


def gen_model(cls, fname, doc, id_field, fields, embedded=False):
    has_doc_id = (id_field is None) and not embedded
    uses_ts = any(t in ("T", "T?", "TS") for _, t, _ in fields)

    imports = set()
    if uses_ts or not embedded:
        imports.add("import 'package:cloud_firestore/cloud_firestore.dart';")
    enum_types = {t.split(":")[1] for _, t, _ in fields if t.startswith(("E:", "E?:"))}
    if enum_types - set(EXTERNAL_ENUMS):
        imports.add("import 'enums.dart';")
    for e in enum_types & set(EXTERNAL_ENUMS):
        imports.add(f"import '{EXTERNAL_ENUMS[e][0]}';")
    for o in {t[2:] for _, t, _ in fields if t.startswith("O:")}:
        ofile = next(f for c, f, *_ in EMBEDDED if c == o)
        imports.add(f"import '{ofile}.dart';")

    L = [HEADER.rstrip("\n"), *sorted(imports, key=lambda i: (0 if "package:" in i else 1, i)), ""]
    L.append(f"/// {doc}")
    L.append(f"class {cls} {{")
    L.append(f"  const {cls}({{")
    if has_doc_id:
        L.append("    required this.id,")
    for n, t, d in fields:
        if is_required(t, d):
            L.append(f"    required this.{n},")
        else:
            cd = ctor_default(t, d)
            L.append(f"    this.{n}{' = ' + cd if cd else ''},")
    L.append("  });")
    L.append("")
    if has_doc_id:
        L.append("  /// Firestore doküman kimliği (dokümanın içinde saklanmaz).")
        L.append("  final String id;")
    for n, t, d in fields:
        L.append(f"  final {dart_type(t)} {n};")
    L.append("")
    if embedded:
        L.append(f"  factory {cls}.fromMap(Map<String, dynamic> map) => {cls}(")
    else:
        L.append(f"  factory {cls}.fromMap(Map<String, dynamic> map, String id) => {cls}(")
        if has_doc_id:
            L.append("        id: id,")
    for n, t, d in fields:
        L.append(f"        {n}: {from_map_expr(n, t, d, id_field)},")
    L.append("      );")
    L.append("")
    if not embedded:
        L.append(f"  factory {cls}.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>")
        L.append(f"      {cls}.fromMap(doc.data() ?? const {{}}, doc.id);")
        L.append("")
    L.append("  Map<String, dynamic> toMap() => {")
    for n, t, d in fields:
        L.append(f"        '{n}': {to_map_expr(n, t)},")
    L.append("      };")
    L.append("")
    L.append(f"  {cls} copyWith({{")
    for n, t, d in fields:
        dt = dart_type(t)
        L.append(f"    {dt if dt.endswith('?') else dt + '?'} {n},")
    L.append("  }) =>")
    L.append(f"      {cls}(")
    if has_doc_id:
        L.append("        id: id,")
    for n, t, d in fields:
        L.append(f"        {n}: {n} ?? this.{n},")
    L.append("      );")
    if uses_ts:
        L.append("")
        L.append("  static DateTime? _date(Object? v) =>")
        L.append("      v is Timestamp ? v.toDate() : (v is DateTime ? v : null);")
    L.append("}")
    L.append("")
    return "\n".join(L)


def gen_enums():
    L = [HEADER]
    for name, values, default in ENUMS:
        L.append(f"enum {name} {{")
        L.append("  " + ",\n  ".join(f"{camel(v)}('{v}')" for v in values) + ";")
        L.append("")
        L.append(f"  const {name}(this.value);")
        L.append("")
        L.append("  /// Firestore'da saklanan değer.")
        L.append("  final String value;")
        L.append("")
        L.append(f"  static {name} fromValue(String? v, [{name} fallback = {name}.{camel(default)}]) =>")
        L.append("      values.firstWhere((e) => e.value == v, orElse: () => fallback);")
        L.append("}")
        L.append("")
    return "\n".join(L)


# ───────────────────────── Test üretimi ─────────────────────────
def sample(n, t, idx):
    if t in ("S", "S?"):
        return f"'test_{n}'"
    if t in ("I", "I?"):
        return str(3 + idx)
    if t in ("D", "D?"):
        return "0.25"
    if t == "B":
        return "true"
    if t in ("T", "T?", "TS"):
        return f"Timestamp.fromMillisecondsSinceEpoch({1767225600000 + idx * 1000})"
    if t == "LS":
        return "['a', 'b']"
    if t == "LM":
        return "[{'k': 'v', 'n': 1}]"
    if t == "M":
        return "{'k': 'v', 'n': 1}"
    if t == "MI":
        return "{'vampire': 2, 'doctor': 1}"
    if t.startswith(("E:", "E?:")):
        e = t.split(":")[1]
        vals = EXTERNAL_ENUMS[e][1] if e in EXTERNAL_ENUMS else next(v for nm, v, _ in ENUMS if nm == e)
        return f"'{vals[-1]}'"
    if t.startswith("O:"):
        o = t[2:]
        ofields = next(f for c, _, _, _, f in EMBEDDED if c == o)
        return sample_map(ofields)
    raise ValueError(t)


def sample_map(fields):
    return "{" + ", ".join(f"'{n}': {sample(n, t, i)}" for i, (n, t, _) in enumerate(fields)) + "}"


def gen_tests():
    L = [HEADER, "import 'package:cloud_firestore/cloud_firestore.dart';",
         "import 'package:flutter_test/flutter_test.dart';", "import 'package:vampizgin/models/models.dart';", "",
         "void main() {", "  group('Model gidiş-dönüş (fromMap → toMap)', () {"]
    for cls, _, doc, _, fields in EMBEDDED:
        L.append(f"    test('{cls}', () {{")
        L.append(f"      final map = <String, dynamic>{sample_map(fields)};")
        L.append(f"      expect({cls}.fromMap(map).toMap(), map);")
        L.append("    });")
    for cls, _, doc, id_field, fields in MODELS:
        L.append(f"    test('{cls} ({doc.split(' · ')[1]})', () {{")
        L.append(f"      final map = <String, dynamic>{sample_map(fields)};")
        L.append(f"      final model = {cls}.fromMap(map, 'doc-1');")
        L.append("      expect(model.toMap(), map);")
        if id_field is None:
            L.append("      expect(model.id, 'doc-1');")
        L.append("    });")
    L.append("  });")
    L.append("")
    L.append("  group('Eksik alanlarda varsayılanlar', () {")
    L.append("    test('AppUser boş dokümanda çökmez', () {")
    L.append("      final u = AppUser.fromMap(const {}, 'uid-1');")
    L.append("      expect(u.uid, 'uid-1');")
    L.append("      expect(u.role, SystemRole.player);")
    L.append("      expect(u.status, UserStatus.active);")
    L.append("      expect(u.settings.theme, 'dark');")
    L.append("    });")
    L.append("    test('Bilinmeyen enum değeri varsayılana düşer', () {")
    L.append("      expect(GamePhase.fromValue('bilinmeyen'), GamePhase.roleReveal);")
    L.append("      expect(Team.fromValue(null), Team.village);")
    L.append("    });")
    L.append("    test('Sunucu zamanı null ise FieldValue yazılır', () {")
    L.append("      final r = Room(id: 'r1', code: 'ABC123', narratorId: 'n', narratorName: 'N', status: RoomStatus.open);")
    L.append("      expect(r.toMap()['createdAt'], isA<FieldValue>());")
    L.append("    });")
    L.append("  });")
    L.append("}")
    L.append("")
    return "\n".join(L)


def main():
    models_dir = os.path.join(ROOT, "lib", "models")
    test_dir = os.path.join(ROOT, "test", "models")
    os.makedirs(models_dir, exist_ok=True)
    os.makedirs(test_dir, exist_ok=True)

    files = {"enums.dart": gen_enums()}
    for cls, fname, doc, id_field, fields in EMBEDDED:
        files[f"{fname}.dart"] = gen_model(cls, fname, doc, id_field, fields, embedded=True)
    for cls, fname, doc, id_field, fields in MODELS:
        files[f"{fname}.dart"] = gen_model(cls, fname, doc, id_field, fields)
    barrel = [HEADER, "export '../core/theme/app_colors.dart' show Rarity;"]
    barrel += [f"export '{f}';" for f in sorted(files)]
    files["models.dart"] = "\n".join(barrel) + "\n"

    for f, content in files.items():
        with open(os.path.join(models_dir, f), "w", encoding="utf-8", newline="\n") as fh:
            fh.write(content)
    with open(os.path.join(test_dir, "models_test.dart"), "w", encoding="utf-8", newline="\n") as fh:
        fh.write(gen_tests())
    print(f"{len(MODELS)} koleksiyon modeli, {len(EMBEDDED)} gömülü tip, {len(ENUMS)} enum üretildi.")


if __name__ == "__main__":
    main()
