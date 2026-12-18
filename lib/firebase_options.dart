// Vampizgin – Firebase yapılandırması
// `flutterfire configure` proje listesine erişemediği için
// `firebase apps:sdkconfig android --project vampizgin` çıktısından elle oluşturuldu.
// Bu değerler gizli değildir; erişim Firestore Security Rules ile korunur.
// FlutterFire ileride çalışırsa bu dosya `flutterfire configure --project=vampizgin`
// ile yeniden üretilebilir.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Vampizgin web platformunu desteklemiyor.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        // TODO: iOS yapılandırması – `firebase apps:sdkconfig ios --project vampizgin`
        throw UnsupportedError('iOS yapılandırması henüz eklenmedi.');
      default:
        throw UnsupportedError(
          'Vampizgin yalnızca Android ve iOS platformlarını destekler.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCISmdegx8m6kAlpbEGbpLIpCsv0oESymU',
    appId: '1:748098228819:android:afd80c85d9407504e86ca6',
    messagingSenderId: '748098228819',
    projectId: 'vampizgin',
    storageBucket: 'vampizgin.firebasestorage.app',
  );
}
