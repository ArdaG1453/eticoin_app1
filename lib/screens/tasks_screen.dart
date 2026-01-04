import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'market_screen.dart';
import 'city_screen.dart';
import 'leaderboard_screen.dart';
import 'profile_screen.dart'; // Profil ekranı için gerekli import

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  int _userCoins = 0;
  final String _uid = FirebaseAuth.instance.currentUser!.uid;
  
  // Firebase'den gelecek dinamik görev havuzu
  List<QueryDocumentSnapshot> _tumGorevler = []; 
  int _suankiSoruIndex = 0;
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _parayiAnlikDinle();
    _gorevleriFirebaseDenGetir();
  }

  // Firestore'dan 'tasks' koleksiyonunu çeken fonksiyon
  void _gorevleriFirebaseDenGetir() async {
    try {
      var snapshot = await FirebaseFirestore.instance.collection('tasks').get();
      if (mounted) {
        setState(() {
          _tumGorevler = snapshot.docs;
          _tumGorevler.shuffle(); // Resimleri karıştır
          _yukleniyor = false;
        });
      }
    } catch (e) {
      debugPrint("Görevler yüklenirken hata oluştu: $e");
    }
  }

  void _parayiAnlikDinle() {
    FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .snapshots()
        .listen((doc) {
      if (doc.exists && mounted) {
        setState(() {
          _userCoins = doc['coins'] ?? 0;
        });
      }
    });
  }

  void _etiketle(String secenek) async {
    if (_tumGorevler.isEmpty) return;

    var suankiData = _tumGorevler[_suankiSoruIndex].data() as Map<String, dynamic>;
    String dogruCevap = suankiData['cevap'];

    if (secenek == dogruCevap) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(_uid).update({
          'coins': FieldValue.increment(10),
        });

        if (mounted) {
          setState(() {
            // Bir sonraki resme geç, liste biterse karıştırıp başa dön
            if (_suankiSoruIndex < _tumGorevler.length - 1) {
              _suankiSoruIndex++;
            } else {
              _tumGorevler.shuffle();
              _suankiSoruIndex = 0;
            }
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Doğru! +10 Coin"), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        debugPrint("Güncelleme hatası: $e");
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Yanlış cevap, tekrar dene!"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Bakiye: $_userCoins Coin"),
        backgroundColor: Colors.amber,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // GÜNCELLENEN KISIM: Profil Detaylarına Gitmek İçin Header
            UserAccountsDrawerHeader(
              onDetailsPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
              },
              decoration: const BoxDecoration(color: Colors.amber),
              accountName: const Text("Oyuncu Profili"),
              accountEmail: const Text("Profil detayları için tıkla"),
              currentAccountPicture: GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
                },
                child: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, color: Colors.amber, size: 40),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.assignment),
              title: const Text("Görevler"),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.shopping_cart),
              title: const Text("Market"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const MarketScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.location_city),
              title: const Text("Şehrim"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const CityScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.leaderboard),
              title: const Text("Liderlik Tablosu"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const LeaderboardScreen()));
              },
            ),
          ],
        ),
      ),
      body: _yukleniyor 
        ? const Center(child: CircularProgressIndicator()) 
        : Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Bu resimde ne görüyorsun?", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                // Firebase'den gelen resmi gösteriyoruz
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network(
                    (_tumGorevler[_suankiSoruIndex].data() as Map<String, dynamic>)['url'],
                    height: 250,
                    width: 300,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 100),
                  ),
                ),
                const SizedBox(height: 40),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: ["Kedi", "Köpek", "Araba", "Bina"].map((String ad) {
                    return ElevatedButton(
                      onPressed: () => _etiketle(ad),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
                      child: Text(ad),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
    );
  }
}