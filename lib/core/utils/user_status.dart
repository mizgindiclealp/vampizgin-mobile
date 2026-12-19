import '../../models/models.dart';

/// Askı durumu – firestore.rules `isActiveUser()` ile aynı mantık:
/// süreli askı, `suspendedUntil` geçince kendiliğinden biter; tarih yoksa kalıcıdır.
extension AppUserStatusX on AppUser {
  bool get isSuspendedNow =>
      status == UserStatus.suspended && (suspendedUntil == null || suspendedUntil!.isAfter(DateTime.now()));
}
