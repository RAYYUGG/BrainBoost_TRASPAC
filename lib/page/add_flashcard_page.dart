import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TeacherAddFlashcardPage extends StatefulWidget {
  final String subjectId;
  final String materialId;
  final String subjectName;
  final String materialTitle;

  const TeacherAddFlashcardPage({
    super.key,
    required this.subjectId,
    required this.materialId,
    required this.subjectName,
    required this.materialTitle,
  });

  @override
  State<TeacherAddFlashcardPage> createState() =>
      _TeacherAddFlashcardPageState();
}

class _TeacherAddFlashcardPageState extends State<TeacherAddFlashcardPage> {
  final _formKey = GlobalKey<FormState>();
  final questionController = TextEditingController();
  final answerController = TextEditingController();

  bool isLoading = false;

  Future<void> _addFlashcard() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('flashcards').add({
        'subject_id': widget.subjectId,
        'material_id': widget.materialId,
        'question': questionController.text.trim(),
        'answer': answerController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Flashcard berhasil ditambahkan ✅'),
          backgroundColor: Colors.green,
        ),
      );

      questionController.clear();
      answerController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e ❌'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    questionController.dispose();
    answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tambah Flashcard - ${widget.materialTitle}'),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: questionController,
                    validator: (v) =>
                    v!.isEmpty ? 'Pertanyaan wajib diisi' : null,
                    decoration: InputDecoration(
                      hintText: 'Masukkan pertanyaan',
                      labelText: 'Pertanyaan',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: answerController,
                    validator: (v) =>
                    v!.isEmpty ? 'Jawaban wajib diisi' : null,
                    decoration: InputDecoration(
                      hintText: 'Masukkan jawaban',
                      labelText: 'Jawaban',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      icon: isLoading
                          ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                          : const Icon(Icons.add),
                      label: Text(
                        isLoading ? 'Menyimpan...' : 'Tambahkan Flashcard',
                        style: const TextStyle(fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: isLoading ? null : _addFlashcard,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            /// Optional: List flashcard sudah ada
            const Text(
              'Flashcards Saat Ini:',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple),
            ),
            const SizedBox(height: 12),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('flashcards')
                  .where('subject_id', isEqualTo: widget.subjectId)
                  .where('material_id', isEqualTo: widget.materialId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                      child: CircularProgressIndicator(
                        color: Colors.deepPurple,
                      ));
                }

                if (snapshot.data!.docs.isEmpty) {
                  return const Text('Belum ada flashcard untuk materi ini');
                }

                final flashcards = snapshot.data!.docs;

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: flashcards.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final fc = flashcards[index];
                    return ListTile(
                      tileColor: Colors.deepPurple[50],
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      title: Text(fc['question']),
                      subtitle: Text(fc['answer']),
                    );
                  },
                );
              },
            )
          ],
        ),
      ),
    );
  }
}
