import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

// GEÇİCİ BAĞLANTI TESTİ – Prompt 01 ile gerçek uygulama iskeletiyle değiştirilecek.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ConnectionTestApp());
}

class ConnectionTestApp extends StatelessWidget {
  const ConnectionTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vampizgin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const ConnectionTestScreen(),
    );
  }
}

class ConnectionTestScreen extends StatelessWidget {
  const ConnectionTestScreen({super.key});

  Future<String> _check() async {
    final app = Firebase.app();
    // Firestore sunucusuna gerçekten ulaşabiliyor muyuz?
    // Kurallar production modunda her şeyi kapattığı için "permission-denied"
    // beklenen ve BAŞARILI bir sonuçtur: sunucuya ulaşıldı demektir.
    try {
      await FirebaseFirestore.instance
          .collection('_ping')
          .doc('test')
          .get(const GetOptions(source: Source.server));
      return 'Firestore: bağlandı ✅';
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        return 'Firestore: sunucuya ulaşıldı ✅\n(kurallar erişimi kapatıyor – beklenen)';
      }
      return 'Firestore hatası: ${e.code}';
    } finally {
      debugPrint('Firebase projesi: ${app.options.projectId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FutureBuilder<String>(
          future: _check(),
          builder: (context, snapshot) {
            final text = snapshot.connectionState == ConnectionState.done
                ? (snapshot.data ?? 'Hata: ${snapshot.error}')
                : 'Firebase\'e bağlanılıyor…';
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🧛 Vampizgin',
                      style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Proje: ${Firebase.app().options.projectId}'),
                  const SizedBox(height: 24),
                  Text(text, textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 18)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
