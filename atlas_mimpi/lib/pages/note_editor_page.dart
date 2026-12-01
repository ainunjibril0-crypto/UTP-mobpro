import 'package:flutter/material.dart';

import '../models/country.dart';
import '../services/wishlist_store.dart';

/// Halaman 4 - menulis / mengubah catatan pribadi untuk satu destinasi.
class NoteEditorPage extends StatefulWidget {
  final Country country;
  const NoteEditorPage({super.key, required this.country});

  @override
  State<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends State<NoteEditorPage> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    final current = wishlistController.find(widget.country.code)?.note ?? '';
    _ctrl = TextEditingController(text: current);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await wishlistController.update(
      widget.country.code,
      note: _ctrl.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Catatan tersimpan')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Catatan ${widget.country.name}'),
        actions: [
          TextButton(onPressed: _save, child: const Text('Simpan')),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: TextField(
          controller: _ctrl,
          autofocus: true,
          maxLines: null,
          expands: true,
          textAlignVertical: TextAlignVertical.top,
          decoration: InputDecoration(
            hintText: 'Kapan ingin ke sana? Mau lihat apa? Perkiraan biaya?',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
    );
  }
}
