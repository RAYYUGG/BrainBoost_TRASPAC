import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddMaterialPage extends StatefulWidget {
  final String subjectId;
  final String subjectName;

  const AddMaterialPage({
    super.key,
    required this.subjectId,
    required this.subjectName,
  });

  @override
  State<AddMaterialPage> createState() => _AddMaterialPageState();
}

class _AddMaterialPageState extends State<AddMaterialPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _urlController = TextEditingController();
  final _xpController = TextEditingController(text: '20');
  final _orderController = TextEditingController(text: '1');

  String materialType = 'video';
  String badge = 'starter';

  String? selectedClassId;
  String? selectedClassName;

  bool isLoading = false;

  final badgeOptions = [
    'starter',
    'fast-learner',
    'master',
    'legend',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _urlController.dispose();
    _xpController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  Future<void> _saveMaterial() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedClassId == null) {
      _showSnack('Pilih kelas terlebih dahulu 📚');
      return;
    }

    setState(() => isLoading = true);

    try {
      await FirebaseFirestore.instance
          .collection('subjects')
          .doc(widget.subjectId)
          .collection('materials')
          .add({
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'type': materialType,
        'content_url': _urlController.text.trim(),
        'class_id': selectedClassId,
        'class_name': selectedClassName,
        'xp': int.parse(_xpController.text),
        'badge': badge,
        'order': int.parse(_orderController.text),
        'hasQuiz': false,
        'created_at': Timestamp.now(),
      });

      if (mounted) {
        _showSnack('Materi berhasil ditambahkan 🎉');
        Navigator.pop(context);
      }
    } catch (e) {
      _showSnack('Gagal menambahkan materi ❌\n$e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('Tambah Materi'),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _headerCard(),
                const SizedBox(height: 20),

                /// INFO MATERI
                _sectionCard(
                  title: 'Informasi Materi',
                  icon: Icons.menu_book,
                  child: Column(
                    children: [
                      _textField(
                        label: 'Judul Materi',
                        hint: 'Contoh: Hukum Newton',
                        controller: _titleController,
                        validator: (v) =>
                        v!.isEmpty ? 'Judul tidak boleh kosong' : null,
                      ),
                      const SizedBox(height: 14),
                      _textField(
                        label: 'Deskripsi',
                        hint: 'Penjelasan singkat materi',
                        controller: _descController,
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                /// KONTEN
                _sectionCard(
                  title: 'Konten Materi',
                  icon: Icons.video_library,
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        value: materialType,
                        decoration: _decoration('Tipe Materi'),
                        items: const [
                          DropdownMenuItem(
                              value: 'video', child: Text('🎬 Video')),
                          DropdownMenuItem(
                              value: 'pdf', child: Text('📄 PDF')),
                          DropdownMenuItem(
                              value: 'link', child: Text('🔗 Link')),
                        ],
                        onChanged: (v) => setState(() => materialType = v!),
                      ),
                      const SizedBox(height: 14),
                      _textField(
                        label: 'URL Materi',
                        hint: 'https://...',
                        controller: _urlController,
                        validator: (v) =>
                        v!.isEmpty ? 'URL tidak boleh kosong' : null,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                /// XP, BADGE, ORDER
                _sectionCard(
                  title: 'Reward & Urutan',
                  icon: Icons.emoji_events,
                  child: Column(
                    children: [
                      _textField(
                        label: 'XP',
                        hint: 'Contoh: 20',
                        controller: _xpController,
                        validator: (v) =>
                        v!.isEmpty ? 'XP wajib diisi' : null,
                      ),
                      const SizedBox(height: 14),

                      DropdownButtonFormField<String>(
                        value: badge,
                        decoration: _decoration('Badge'),
                        items: badgeOptions
                            .map(
                              (b) => DropdownMenuItem(
                            value: b,
                            child: Text(b),
                          ),
                        )
                            .toList(),
                        onChanged: (v) => setState(() => badge = v!),
                      ),

                      const SizedBox(height: 14),

                      _textField(
                        label: 'Urutan Materi',
                        hint: 'Contoh: 1',
                        controller: _orderController,
                        validator: (v) =>
                        v!.isEmpty ? 'Order wajib diisi' : null,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                /// KELAS
                _sectionCard(
                  title: 'Target Kelas',
                  icon: Icons.class_,
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('classes')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const LinearProgressIndicator();
                      }

                      return DropdownButtonFormField<String>(
                        decoration: _decoration('Pilih Kelas'),
                        value: selectedClassId,
                        items: snapshot.data!.docs.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return DropdownMenuItem(
                            value: doc.id,
                            child: Text(data['name']),
                          );
                        }).toList(),
                        onChanged: (value) {
                          final doc = snapshot.data!.docs
                              .firstWhere((d) => d.id == value);
                          setState(() {
                            selectedClassId = value;
                            selectedClassName =
                            (doc.data() as Map)['name'];
                          });
                        },
                      );
                    },
                  ),
                ),

                const SizedBox(height: 30),

                /// BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : _saveMaterial,
                    icon: const Icon(Icons.save),
                    label: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                      'Simpan Materi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// ================= UI =================

  Widget _headerCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue, Colors.blue.shade700],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(Icons.school, color: Colors.white, size: 36),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              widget.subjectName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.blue),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _textField({
    required String label,
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: TextInputType.number,
      validator: validator,
      decoration: _decoration(hint).copyWith(labelText: label),
    );
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF6F7FB),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }
}
