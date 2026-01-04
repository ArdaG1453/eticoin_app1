import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart'; // Yeni oluşturduğumuz dosyayı içeri aktarıyoruz

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const VeriEtiketlemeUygulamasi());
}

class VeriEtiketlemeUygulamasi extends StatelessWidget {
  const VeriEtiketlemeUygulamasi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Veri Etiketleme Oyunu',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const GirisSayfasi(), // Uygulama açılışında login ekranı gelsin
    );
  }
}