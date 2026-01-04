import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  // Bina satın alma fonksiyonu
  void _binaSatinAl(BuildContext context, String binaAdi, int fiyat) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final userRef = FirebaseFirestore.instance.collection('users').doc(uid);

    var userDoc = await userRef.get();
    int mevcutPara = userDoc['coins'];

    if (mevcutPara >= fiyat) {
      // Parasını düş ve envanterine ekle
      await userRef.update({
        'coins': FieldValue.increment(-fiyat),
        'inventory': FieldValue.arrayUnion([binaAdi]) 
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("$binaAdi satın alındı!")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Yetersiz bakiye!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Market"), backgroundColor: Colors.green),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _marketItem(context, "Küçük Ev", 50, Icons.home),
          _marketItem(context, "Market", 150, Icons.store),
          _marketItem(context, "Gökdelen", 500, Icons.location_city),
        ],
      ),
    );
  }

  Widget _marketItem(BuildContext context, String ad, int fiyat, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 40, color: Colors.blue),
        title: Text(ad),
        subtitle: Text("$fiyat Coin"),
        trailing: ElevatedButton(
          onPressed: () => _binaSatinAl(context, ad, fiyat),
          child: const Text("Satın Al"),
        ),
      ),
    );
  }
}