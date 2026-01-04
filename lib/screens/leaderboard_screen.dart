import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("En Değerli Şehirler"),
        backgroundColor: Colors.deepPurple,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          // 1. Verileri listeye al ve puanlarını hesapla
          List<DocumentSnapshot> users = snapshot.data!.docs;

          // 2. Kullanıcıları toplam değere göre sırala
          users.sort((a, b) {
            int aCoins = a['coins'] ?? 0;
            int bCoins = b['coins'] ?? 0;
            
            // map_data bir Map olduğu için uzunluğunu alıyoruz
            int aBuildings = (a['map_data'] as Map).length;
            int bBuildings = (b['map_data'] as Map).length;

            // Formül: Mevcut Para + (Bina sayısı * 100)
            int aTotal = aCoins + (aBuildings * 100);
            int bTotal = bCoins + (bBuildings * 100);

            return bTotal.compareTo(aTotal); // Büyükten küçüğe
          });

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              var user = users[index];
              int coins = user['coins'] ?? 0;
              int buildCount = (user['map_data'] as Map).length;
              int totalScore = coins + (buildCount * 100);

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: index == 0 ? Colors.amber : (index == 1 ? Colors.grey[400] : Colors.brown[300]),
                  child: Text("${index + 1}", style: const TextStyle(color: Colors.white)),
                ),
                title: Text(user['username'] ?? "İsimsiz Oyuncu", style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text("$buildCount Bina | $coins Nakit"),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text("Şehir Değeri", style: TextStyle(fontSize: 10)),
                    Text(
                      "$totalScore",
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepPurple, fontSize: 16),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}