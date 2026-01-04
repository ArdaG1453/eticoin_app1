import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CityScreen extends StatefulWidget {
  const CityScreen({super.key});

  @override
  State<CityScreen> createState() => _CityScreenState();
}

class _CityScreenState extends State<CityScreen> {
  final String _uid = FirebaseAuth.instance.currentUser!.uid;

  // 4. ADIM: Bina Yerleştirme ve Veritabanı Güncelleme Fonksiyonu
  void _binaYerlestir(int index, List inventory) async {
    if (inventory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Envanterinde bina yok! Marketten alışveriş yap.")),
      );
      return;
    }

    // Envanterdeki ilk binayı alalım
    String yerlesecekBina = inventory[0];

    try {
      // Firestore Güncellemesi:
      // 1. map_data içine index anahtarıyla binayı ekler.
      // 2. Kullanılan binayı envanter listesinden siler.
      await FirebaseFirestore.instance.collection('users').doc(_uid).update({
        'map_data.${index.toString()}': yerlesecekBina,
        'inventory': FieldValue.arrayRemove([yerlesecekBina]),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("$yerlesecekBina başarıyla yerleştirildi!")),
        );
      }
    } catch (e) {
      debugPrint("Yerleştirme hatası: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Şehir Tasarımı"),
        backgroundColor: Colors.blue,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(_uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("Bir hata oluştu"));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          // Veritabanındaki verileri çekiyoruz
          var data = snapshot.data!.data() as Map<String, dynamic>;
          List inventory = data['inventory'] ?? [];
          Map mapData = data['map_data'] ?? {};

          return Column(
            children: [
              // Üst Kısım: Envanter Bilgisi
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.blue.withValues(alpha: 0.1),
                child: Row(
                  children: [
                    const Icon(Icons.inventory, color: Colors.blue),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Envanter: ${inventory.isEmpty ? 'Boş' : inventory.join(', ')}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Orta Kısım: 10x10 Şehir Izgarası
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GridView.builder(
                    itemCount: 100, // 10x10 Harita
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 10,
                      crossAxisSpacing: 2,
                      mainAxisSpacing: 2,
                    ),
                    itemBuilder: (context, index) {
                      // Bu karede bina var mı kontrol et
                      String? binaTipi = mapData[index.toString()];

                      return GestureDetector(
                        onTap: () => _binaYerlestir(index, inventory),
                        child: Container(
                          decoration: BoxDecoration(
                            color: binaTipi != null ? Colors.green[100] : Colors.grey[200],
                            border: Border.all(color: Colors.black12, width: 0.5),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Center(
                            child: binaTipi != null
                                ? Icon(_binaIconuGetir(binaTipi), size: 18, color: Colors.green[800])
                                : Text("$index", style: const TextStyle(fontSize: 7, color: Colors.black26)),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              
              const Padding(
                padding: EdgeInsets.all(12.0),
                child: Text(
                  "Kareye dokunarak envanterdeki binayı yerleştir.",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Bina ismine göre ikon belirleyen yardımcı fonksiyon
  IconData _binaIconuGetir(String ad) {
    switch (ad) {
      case "Küçük Ev": return Icons.home;
      case "Market": return Icons.store;
      case "Gökdelen": return Icons.location_city;
      default: return Icons.business;
    }
  }
}