import 'package:firebase_auth/firebase_auth.dart';

import '../constants/strings.dart';

/// Uygulama genelinde kullanılan hata tipi.
/// Repository'ler Firebase hatalarını bu tipe çevirir; UI yalnızca [message]'ı gösterir.
/// docs/03-technical-architecture.md §4 madde 5
class AppException implements Exception {
  const AppException(this.code, this.message, {this.cause});

  /// Makine tarafından okunabilir kod (ör. permission-denied, not-found).
  final String code;

  /// Kullanıcıya gösterilecek Türkçe mesaj.
  final String message;

  final Object? cause;

  bool get isPermissionDenied => code == 'permission-denied';
  bool get isNotFound => code == 'not-found';

  /// Herhangi bir hatayı AppException'a çevirir.
  factory AppException.from(Object error) {
    if (error is AppException) return error;
    if (error is FirebaseAuthException) {
      return AppException(error.code, _authMessage(error.code), cause: error);
    }
    if (error is FirebaseException) {
      return AppException(error.code, _firestoreMessage(error.code), cause: error);
    }
    return AppException('unknown', AppStrings.genericError, cause: error);
  }

  /// docs/modules/auth.md §7 – hangi alanın yanlış olduğu söylenmez.
  static String _authMessage(String code) => switch (code) {
        'invalid-credential' ||
        'user-not-found' ||
        'wrong-password' ||
        'invalid-email' =>
          'E-posta veya şifre hatalı.',
        'email-already-in-use' => 'Bu e-posta ile zaten bir hesap var.',
        'weak-password' => 'Şifre çok zayıf.',
        'too-many-requests' => 'Çok fazla deneme yaptın, biraz sonra tekrar dene.',
        'network-request-failed' => AppStrings.networkError,
        'user-disabled' => 'Bu hesap devre dışı bırakılmış.',
        _ => AppStrings.genericError,
      };

  static String _firestoreMessage(String code) => switch (code) {
        'permission-denied' => AppStrings.noPermission,
        'not-found' => 'Aradığın kayıt bulunamadı.',
        'unavailable' => AppStrings.networkError,
        'already-exists' => 'Bu kayıt zaten var.',
        'failed-precondition' => 'Bu işlem şu an yapılamıyor.',
        'deadline-exceeded' => 'İşlem zaman aşımına uğradı. Tekrar dene.',
        _ => AppStrings.genericError,
      };

  @override
  String toString() => 'AppException($code): $message';
}

/// Repository metotlarını sarar: Firebase hatası → AppException.
Future<T> guard<T>(Future<T> Function() body) async {
  try {
    return await body();
  } catch (e) {
    throw AppException.from(e);
  }
}
