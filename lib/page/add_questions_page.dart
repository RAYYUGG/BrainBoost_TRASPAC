import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddQuestionPage extends StatefulWidget {
  final String quizId;
  final int totalQuestions;

  const AddQuestionPage({
    super.key,
    required this.quizId,
    required this.totalQuestions,
  });

  @override
  State<AddQuestionPage> createState() => _AddQuestionPageState();
}

class _AddQuestionPageState extends State<AddQuestionPage> {
  final _formKey = GlobalKey<FormState>();

  final _questionController = TextEditingController();
  final _explainController = TextEditingController();
  final _scoreController = TextEditingController();

  final List<TextEditingController> _optionControllers =
  List.generate(4, (_) => TextEditingController());

  int _correctIndex = 0;
  bool _isLoading = false;
  int _currentCount = 0;

  @override
  void initState() {
    super.initState();
    _loadQuestionCount();
  }

  Future<void> _loadQuestionCount() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('quizzes')
        .doc(widget.quizId)
        .collection('questions')
        .get();

    setState(() => _currentCount = snapshot.docs.length);
  }

  Future<void> _saveQuestion() async {
    if (!_formKey.currentState!.validate()) return;
    if (_currentCount >= widget.totalQuestions) return;

    setState(() => _isLoading = true);

    try {
      await FirebaseFirestore.instance
          .collection('quizzes')
          .doc(widget.quizId)
          .collection('questions')
          .add({
        'question': _questionController.text.trim(),
        'options': _optionControllers.map((e) => e.text.trim()).toList(),
        'correct_index': _correctIndex,
        'explain': _explainController.text.trim(),
        'score': int.parse(_scoreController.text),
        'order': _currentCount + 1,
        'created_at': Timestamp.now(),
      });

      _clearForm();
      _loadQuestionCount();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Soal berhasil ditambahkan ✅')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menambah soal ❌\n$e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _clearForm() {
    _questionController.clear();
    _explainController.clear();
    _scoreController.clear();
    for (var c in _optionControllers) {
      c.clear();
    }
    _correctIndex = 0;
  }

  @override
  void dispose() {
    _questionController.dispose();
    _explainController.dispose();
    _scoreController.dispose();
    for (var c in _optionControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isFull = _currentCount >= widget.totalQuestions;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('Tambah Soal'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                /// PROGRESS
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.quiz),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Soal $_currentCount / ${widget.totalQuestions}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                if (isFull)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      '✅ Semua soal sudah ditambahkan',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),

                if (!isFull) ...[
                  /// QUESTION
                  const Text('Pertanyaan'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _questionController,
                    maxLines: 3,
                    decoration: _inputDecoration('Tulis soal di sini'),
                    validator: (v) =>
                    v!.isEmpty ? 'Pertanyaan wajib diisi' : null,
                  ),

                  const SizedBox(height: 16),

                  /// OPTIONS
                  const Text('Pilihan Jawaban'),
                  const SizedBox(height: 6),
                  ...List.generate(4, (i) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Radio<int>(
                            value: i,
                            groupValue: _correctIndex,
                            onChanged: (v) =>
                                setState(() => _correctIndex = v!),
                          ),
                          Expanded(
                            child: TextFormField(
                              controller: _optionControllers[i],
                              decoration: _inputDecoration(
                                'Opsi ${String.fromCharCode(65 + i)}',
                              ),
                              validator: (v) =>
                              v!.isEmpty ? 'Tidak boleh kosong' : null,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 16),

                  /// SCORE
                  const Text('Skor Soal'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _scoreController,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration('Contoh: 10'),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Skor wajib diisi';
                      if (int.tryParse(v) == null) return 'Harus angka';
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  /// EXPLAIN
                  const Text('Pembahasan'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _explainController,
                    maxLines: 3,
                    decoration:
                    _inputDecoration('Penjelasan jawaban benar'),
                  ),

                  const SizedBox(height: 32),

                  /// SAVE BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveQuestion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                        'Simpan Soal',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }
}
