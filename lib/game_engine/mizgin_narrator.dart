import 'dart:math';

import 'engine_models.dart';

/// Mizgin gazetesi – hikâyeleştirilmiş duyurular. 07-game-rules §4.4, FR-GAME-05, FR-GAME-15
/// Şablonlardaki {isim} yer tutucusu oyuncu adıyla değiştirilir.
class MizginNarrator {
  const MizginNarrator();

  static const deathTemplates = [
    'Mizgin olsun ki… olmasın! {isim} sabah kuyunun başında soluk benzi ve boynundaki iki küçük izle bulundu.',
    'Köy meydanında çan çaldı: {isim} gece yarısı evinden çıkmış ve bir daha dönmemiş. Kapının önünde yalnızca bir yarasa tüyü vardı.',
    'Fırıncı sabah ekmekleri dağıtırken {isim}\'in kapısını açık buldu. İçeride kimse yoktu, yalnızca devrilmiş bir mum ve soğumuş bir çay.',
    'Ağlayan bir horoz sesiyle uyandı köy. {isim} değirmenin gölgesinde, gözleri açık, son kez göğe bakıyordu.',
    'Gazetemizin acı haberi: {isim} artık aramızda değil. Komşular gece boyunca pencereye vuran bir şey duyduklarını söylüyor.',
  ];

  static const savedTemplates = [
    'Köye müjde! Dün gece bir vampir pencereleri yokladı ama doktorun sarımsağı işe yaradı. Kimse ölmedi.',
    'Mizgin geldi: Gece boyunca çığlıklar duyuldu ama sabah herkes yerindeydi. Birileri köyün doktoruna bir teşekkür borçlu.',
    'Kapısının önünde kanlı bir pelerin parçası bulundu ama kendisi sapasağlam! Doktorun nöbeti boşa çıkmadı.',
  ];

  static const quietTemplates = [
    'Sessiz bir gece. Ne bir çığlık, ne bir ayak sesi. Bu sessizlik kimseyi rahatlatmıyor…',
    'Köye müjde: Bu gece kimse ölmedi. Vampirler aç mı uyudu, yoksa bir şeyler mi planlıyor?',
  ];

  static const voteTemplates = [
    'Köy kararını verdi: {isim} meydanda sorguya çekildi ve köyden sürüldü.',
    'Oylar sayıldı, hüküm verildi. {isim} için darağacı hazırlandı.',
    'Kalabalık tek ses oldu: "{isim}!" Köyün öfkesi bu gün ona yöneldi.',
  ];

  static const tieTemplates = [
    'Köy ikiye bölündü, oylar eşit çıktı. Bugün kimse sürülmedi.',
    'Tartışmalar yükseldi ama karar çıkmadı. Güneş batarken herkes birbirine şüpheyle bakıyordu.',
  ];

  String _pick(List<String> list, Random rng, String name) =>
      list[rng.nextInt(list.length)].replaceAll('{isim}', name);

  /// Sabah duyurusu.
  String morningText(NightResult r, Map<String, String> names, Random rng) {
    if (r.victimId != null) return _pick(deathTemplates, rng, names[r.victimId] ?? 'Biri');
    if (r.savedId != null) return _pick(savedTemplates, rng, names[r.savedId] ?? 'Biri');
    return _pick(quietTemplates, rng, '');
  }

  /// Oylama sonucu duyurusu.
  String voteText(VoteResult r, Map<String, String> names, Random rng) {
    if (r.eliminatedId != null) return _pick(voteTemplates, rng, names[r.eliminatedId] ?? 'Biri');
    return _pick(tieTemplates, rng, '');
  }

  /// Haberci notu – "Okur İhbarı" kutusu. FR-GAME-15
  String heraldText(String note, String targetName) =>
      '📜 OKUR İHBARI – Gazetemize ulaşan imzasız bir mektupta şöyle yazıyor: '
      '"$note" (Konu: $targetName)';

  /// Köy Delisi zaferi. FR-GAME-14
  String jesterWinText(String name) =>
      '🃏 Son gülen deli oldu! $name köyü kendini asmaya ikna etti ve oyunu tek başına kazandı.';

  String gameOverText(Winner w) => switch (w) {
        Winner.village => '☀️ Şafak söktü, son vampir de yakalandı. Köy kurtuldu!',
        Winner.vampire => '🌑 Köyde ışıklar birer birer söndü. Gece artık vampirlerin.',
        Winner.jester => '🃏 Kimse kazanamadı… Köy Delisi hariç.',
      };
}
