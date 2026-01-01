import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddQuizPage extends StatefulWidget {
  final String materialId;

  const AddQuizPage({super.key, required this.materialId});

  @override
  State<AddQuizPage> createState() => _AddQuizPageState();
}

class _AddQuizPageState extends State<AddQuizPage> {
  final _titleController = TextEditingController();
  final _totalQuestionController = TextEditingController();
  final _timeController = TextEditingController();

  String difficulty = 'Easy';
  int xpReward = 0;

  void _calculateXP() {
    final total = int.tryParse(_totalQuestionController.text) ?? 0;

    int baseXP = total * 10;

    switch (difficulty) {
      case 'Medium':
        baseXP += 50;
        break;
      case 'Hard':
        baseXP += 100;
        break;
    }

    setState(() {
      xpReward = baseXP;
    });
  }

  Future<void> _saveQuiz() async {
    if (_titleController.text.isEmpty ||
        _totalQuestionController.text.isEmpty ||
        _timeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi semua data')),
      );
      return;
    }

    try {
      // 1️⃣ Simpan quiz
      await FirebaseFirestore.instance.collection('quizzes').add({
        'title': _titleController.text,
        'material_id': widget.materialId,
        'total_questions': int.parse(_totalQuestionController.text),
        'time_limit': int.parse(_timeController.text),
        'difficulty': difficulty,
        'xp_reward': xpReward,
        'created_at': Timestamp.now(),
      });

      await FirebaseFirestore.instance
          .collection('materials')
          .doc(widget.materialId)
          .update({
        'hasQuiz': true,
      });

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan quiz: $e')),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Quiz'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _headerCard(),
          const SizedBox(height: 20),

          _inputField(
            controller: _titleController,
            label: 'Judul Quiz',
            icon: Icons.title,
          ),
          const SizedBox(height: 16),

          _inputField(
            controller: _totalQuestionController,
            label: 'Jumlah Soal',
            icon: Icons.help_outline,
            keyboard: TextInputType.number,
            onChanged: (_) => _calculateXP(),
          ),
          const SizedBox(height: 16),

          _inputField(
            controller: _timeController,
            label: 'Time Limit (detik)',
            icon: Icons.timer,
            keyboard: TextInputType.number,
          ),
          const SizedBox(height: 20),

          _difficultySelector(),
          const SizedBox(height: 24),

          _rewardCard(),
          const SizedBox(height: 30),

          ElevatedButton.icon(
            onPressed: _saveQuiz,
            icon: const Icon(Icons.save),
            label: const Text('Simpan Quiz'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= UI =================

  Widget _headerCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            '🎯 Buat Quiz Baru',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Atur tantangan & reward untuk siswa',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboard = TextInputType.text,
    Function(String)? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  Widget _difficultySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tingkat Kesulitan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Row(
          children: ['Easy', 'Medium', 'Hard'].map((level) {
            final isSelected = difficulty == level;

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    difficulty = level;
                    _calculateXP();
                  });
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.deepPurple
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      level,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _rewardCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.amber.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.stars, color: Colors.orange, size: 36),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Reward Quiz',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '$xpReward XP',
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.deepOrange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
