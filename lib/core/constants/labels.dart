import '../../models/models.dart';

/// Ekranlarda gösterilen Türkçe etiketler (enum → metin)
abstract final class Labels {
  static String role(SystemRole r) => switch (r) {
        SystemRole.admin => 'Sistem Yöneticisi',
        SystemRole.designer => 'Kart Tasarımcısı',
        SystemRole.moderator => 'Moderatör',
        SystemRole.player => 'Oyuncu',
        SystemRole.spectator => 'İzleyici',
      };

  static String status(UserStatus s) => switch (s) {
        UserStatus.active => 'Aktif',
        UserStatus.warned => 'Uyarıldı',
        UserStatus.suspended => 'Askıda',
      };

  static String reason(ReportReason r) => switch (r) {
        ReportReason.cheating => 'Hile',
        ReportReason.abuse => 'Hakaret / kötü davranış',
        ReportReason.inappropriateName => 'Uygunsuz isim',
        ReportReason.other => 'Diğer',
      };

  static String team(Team t) => switch (t) {
        Team.village => 'Köy',
        Team.vampire => 'Vampir',
        Team.neutral => 'Tarafsız',
      };

  static String nightAction(NightActionType? a) => switch (a) {
        null => 'Yok',
        NightActionType.bite => 'Isır',
        NightActionType.protect => 'Koru',
        NightActionType.inspect => 'Sorgula',
        NightActionType.dig => 'Mezar kaz',
        NightActionType.heraldNote => 'İhbar notu',
        NightActionType.hunterShot => 'Son atış',
      };

  static String moderation(ModerationActionType a) => switch (a) {
        ModerationActionType.warn => 'Uyarı',
        ModerationActionType.suspend => 'Askı',
        ModerationActionType.unsuspend => 'Askı kaldırıldı',
        ModerationActionType.roleChange => 'Rol değişikliği',
      };

  static String awardRule(AwardRule r) => switch (r) {
        AwardRule.participation => 'Katılım',
        AwardRule.winAsVampire => 'Vampir olarak kazan',
        AwardRule.winAsVillage => 'Köylü olarak kazan',
        AwardRule.sneakiestVampire => 'En sinsi vampir',
        AwardRule.doctorSave => 'Doktor kurtarışı',
        AwardRule.seerFoundVampire => 'Gözcü vampir buldu',
        AwardRule.hunterTookVampire => 'Avcı vampiri vurdu',
        AwardRule.mvp => 'MVP',
        AwardRule.survivorAllNights => 'Tüm geceleri atlat',
        AwardRule.jesterWin => 'Köy Delisi kazandı',
        AwardRule.heraldHit => 'Haberci isabeti',
        AwardRule.lordFooledSeer => 'Lord Gözcü\'yü kandırdı',
        AwardRule.luckyDrop => 'Şans (%)',
      };
}
