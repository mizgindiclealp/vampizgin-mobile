import 'dart:math';

import 'engine_models.dart';

/// Gece çözümleme – 07-game-rules §4.3, FR-GAME-04, FR-GAME-15, FR-GAME-16
///
/// Sıra (deterministik):
/// 1. Doktor koruması  2. Vampir hedefi (çoğunluk)  3. Ölüm / kurtuluş
/// 4. Avcı kontrolü (çağıran: [NightResult.hunterPendingId])
/// 5. Gözcü / Sarhoş Köylü / Mezar Kazıcı sonuçları  6. Haberci notu
/// 7. Kazanma kontrolü (çağıran: WinChecker)
class NightResolver {
  const NightResolver();

  /// [narratorChoice]: Vampir oyları eşit çıktığında anlatıcının seçtiği hedef.
  NightResult resolve({
    required List<EnginePlayer> players,
    required List<NightAction> actions,
    required Random rng,
    String? narratorChoice,
  }) {
    final byId = {for (final p in players) p.id: p};
    final updated = <String, EnginePlayer>{};
    EnginePlayer current(String id) => updated[id] ?? byId[id]!;

    // Yalnızca canlı, kendi rolüne uygun aksiyonlar geçerlidir; oyuncu başına son aksiyon.
    final valid = <String, NightAction>{};
    for (final a in actions) {
      final actor = byId[a.actorId];
      final target = byId[a.targetId];
      if (actor == null || target == null || !actor.alive) continue;
      if (actor.role.action != a.kind) continue;
      valid[a.actorId] = a;
    }

    // 1. Doktor koruması
    String? protectedId;
    for (final a in valid.values.where((a) => a.kind == ActionKind.protect)) {
      final doctor = byId[a.actorId]!;
      final target = byId[a.targetId]!;
      if (!target.alive) continue;
      if (doctor.doctorLastProtectedId == a.targetId) continue; // üst üste aynı kişi olmaz
      final isSelf = a.targetId == doctor.id;
      if (isSelf && doctor.doctorSelfProtectUsed) continue; // kendini yalnızca 1 kez
      protectedId = a.targetId;
      updated[doctor.id] = current(doctor.id).copyWith(
        doctorLastProtectedId: a.targetId,
        doctorSelfProtectUsed: doctor.doctorSelfProtectUsed || isSelf,
      );
    }

    // 2. Vampir hedefi: çoğunluk, eşitlikte anlatıcı
    final bites = <String, int>{};
    for (final a in valid.values.where((a) => a.kind == ActionKind.bite)) {
      if (!byId[a.targetId]!.alive) continue;
      bites[a.targetId] = (bites[a.targetId] ?? 0) + 1;
    }
    String? biteTarget;
    if (bites.isNotEmpty) {
      final top = bites.values.reduce(max);
      final leaders = [for (final e in bites.entries) if (e.value == top) e.key];
      if (leaders.length == 1) {
        biteTarget = leaders.single;
      } else if (narratorChoice != null && leaders.contains(narratorChoice)) {
        biteTarget = narratorChoice;
      } else {
        return NightResult(tieCandidates: leaders..sort());
      }
    }

    // 3. Ölüm / kurtuluş
    String? victimId;
    String? savedId;
    if (biteTarget != null) {
      if (biteTarget == protectedId) {
        savedId = biteTarget;
      } else {
        victimId = biteTarget;
        updated[biteTarget] = current(biteTarget).copyWith(alive: false);
      }
    }

    // 5. Özel sonuçlar
    final privateResults = <String, PrivateResult>{};
    final inspectedLords = <String>{};
    for (final a in valid.values) {
      final actor = byId[a.actorId]!;
      final target = byId[a.targetId]!;
      switch (a.kind) {
        case ActionKind.inspect:
          var seen = target.role.appearsAs == Side.vampire ? Side.vampire : Side.village;
          if (actor.role.isUnreliable && rng.nextBool()) {
            // Sarhoş Köylü: %50 ihtimalle ters sonuç
            seen = seen == Side.vampire ? Side.village : Side.vampire;
          }
          if (!actor.role.isUnreliable && target.role.key == 'vampire_lord') {
            inspectedLords.add(target.id);
          }
          privateResults[actor.id] =
              PrivateResult(kind: a.kind, targetId: target.id, result: seen.name);
        case ActionKind.dig:
          // Yalnızca bu geceden ÖNCE ölmüş oyuncular kazılabilir; ölü yoksa atlanır.
          if (!target.alive) {
            privateResults[actor.id] =
                PrivateResult(kind: a.kind, targetId: target.id, result: target.role.key);
          }
        case ActionKind.bite || ActionKind.protect || ActionKind.heraldNote || ActionKind.hunterShot:
          break;
      }
    }

    // 6. Haberci notu (öldüğü gece bile yayımlanır)
    HeraldNote? note;
    final heraldAction = valid.values.where((a) => a.kind == ActionKind.heraldNote).firstOrNull;
    if (heraldAction != null) {
      final herald = byId[heraldAction.actorId]!;
      final uses = herald.actionUsesLeft ?? herald.role.actionUses;
      final text = (heraldAction.text ?? '').trim();
      if ((uses == null || uses > 0) && text.isNotEmpty) {
        note = HeraldNote(
          authorId: herald.id,
          targetId: heraldAction.targetId,
          text: text.length > 200 ? text.substring(0, 200) : text,
        );
        if (uses != null) {
          updated[herald.id] = current(herald.id).copyWith(actionUsesLeft: uses - 1);
        }
      }
    }

    return NightResult(
      victimId: victimId,
      savedId: savedId,
      privateResults: privateResults,
      heraldNote: note,
      inspectedLordIds: inspectedLords,
      updatedPlayers: updated,
    );
  }
}
