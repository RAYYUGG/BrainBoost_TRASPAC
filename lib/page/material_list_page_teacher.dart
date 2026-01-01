import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'quiz_list_page.dart';
import 'add_material_page.dart'; // pastikan halaman ini sudah dibuat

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
    return Scaffold(
      appBar: AppBar(
        title: Text(subjectName),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // Navigasi ke halaman AddMaterialPage
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddMaterialPage(
                    subjectId: subjectId,
                    subjectName: subjectName,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('subjects')
            .doc(subjectId)
            .collection('materials')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.data!.docs.isEmpty) {
            return _emptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;

              return _materialCard(
                context,
                materialId: doc.id,
                title: data['title'],
                description: data['description'] ?? 'Materi pembelajaran',
                quizCount: data['quiz_count'] ?? 0,
                index: index,
              );
            },
          );
        },
      ),
    );
  }

  Widget _materialCard(
      BuildContext context, {
        required String materialId,
        required String title,
        required String description,
        required int quizCount,
        required int index,
      }) {
    final colors = [
      const LinearGradient(
        colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
      ),
      const LinearGradient(
        colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
      ),
      const LinearGradient(
        colors: [Color(0xFFFF512F), Color(0xFFF09819)],
      ),
    ];

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => QuizListPage(
              materialId: materialId,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: colors[index % colors.length],
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            // ICON
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),

            // TEXT
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 13,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),

                  // QUIZ INFO
                  Row(
                    children: [
                      const Icon(Icons.quiz, color: Colors.white, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        '$quizCount Quiz',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  )
                ],
              ),
            ),

            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.menu_book, size: 80, color: Colors.grey),
          SizedBox(height: 12),
          Text(
            'Belum ada materi',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
