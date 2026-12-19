import 'package:vampizgin/models/models.dart';

/// Testlerde kullanılan kısa kullanıcı kurucu.
AppUser testUser(String id, {SystemRole role = SystemRole.player}) => AppUser(
      uid: id,
      email: '$id@test.com',
      username: id,
      displayName: id.toUpperCase(),
      role: role,
      status: UserStatus.active,
    );
