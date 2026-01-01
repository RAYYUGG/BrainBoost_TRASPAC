import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../widgets/material_card.dart';
import 'material_detail_page.dart';

class MaterialListPage extends StatelessWidget {
  final String subjectId;
  final String subjectName;

  const MaterialListPage({
    super.key,
    required this.subjectId,
    required this.subjectName,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FF),
      appBar: AppBar(
        title: Text(subjectName),
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('subjects')
            .doc(subjectId)
            .collection('materials')
            .orderBy('order')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
                child: CircularProgressIndicator());
          }

          final materials = snapshot.data!.docs;

          return StreamBuilder<QuerySnapshot>(
            stream: user == null
                ? null
                : FirebaseFirestore.instance
                .collection('user_materials')
                .doc(user.uid)
                .collection('materials')
                .snapshots(),
            builder: (context, userSnap) {
              final completedMap = <String, bool>{};

              if (userSnap.hasData) {
                for (var doc in userSnap.data!.docs) {
                  completedMap[doc.id] =
                      doc['completed'] == true;
                }
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: materials.length,
                itemBuilder: (context, index) {
                  final doc = materials[index];
                  final data =
                  doc.data() as Map<String, dynamic>;

                  return MaterialCard(
                    title: data['title'],
                    order: data['order'],
                    xp: data['xp'] ?? 20,
                    badge: data['badge'] ?? 'starter',
                    completed:
                    completedMap[doc.id] == true,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              MaterialDetailPage(
                                materialId: doc.id,
                                title: data['title'],
                                subjectId: subjectId,
                                contentUrl: data['content_url'],
                                contentType: data['type'],          // 🔥 WAJIB
                                description: data['description'],   // 🔥 WAJIB
                                hasQuiz: data['hasQuiz'] ?? false,  // 🔥 WAJIB
                                xp: data['xp'] ?? 20,
                                badge: data['badge'] ?? 'starter',
                              ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
