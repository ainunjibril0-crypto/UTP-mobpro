import 'package:flutter/material.dart';

import '../models/country.dart';
import '../services/wishlist_store.dart';
import '../utils/format.dart';
import '../widgets/flag_image.dart';
import 'note_editor_page.dart';

/// Halaman 2 - detail negara + tombol simpan ke daftar impian dan
/// ringkasan catatan pribadi (jika sudah disimpan).
class DetailPage extends StatelessWidget {
  final Country country;
  const DetailPage({super.key, required this.country});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(country.name)),
      body: ListenableBuilder(
        listenable: wishlistController,
        builder: (context, _) {
          final wish = wishlistController.find(country.code);
          final saved = wish != null;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Center(
                child: FlagImage(
                  url: country.flagUrl,
                  width: 240,
                  height: 160,
                  radius: 14,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                country.officialName,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      _InfoRow(Icons.location_city, 'Ibu kota', country.capital),
                      _InfoRow(Icons.map_outlined, 'Wilayah',
                          regionId(country.region)),
                      _InfoRow(Icons.groups_outlined, 'Populasi',
                          '${formatNumber(country.population)} jiwa'),
                      _InfoRow(Icons.square_foot, 'Luas',
                          '${formatNumber(country.area)} km²'),
                      _InfoRow(
                        Icons.translate,
                        'Bahasa',
                        country.languages.isEmpty
                            ? '-'
                            : country.languages.join(', '),
                      ),
                      _InfoRow(
                        Icons.payments_outlined,
                        'Mata uang',
                        country.currencies.isEmpty
                            ? '-'
                            : country.currencies.join(', '),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => wishlistController.toggle(country),
                icon: Icon(saved ? Icons.bookmark_remove : Icons.bookmark_add),
                label: Text(saved
                    ? 'Hapus dari Impianku'
                    : 'Simpan ke Impianku'),
              ),
              if (saved) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.edit_note, color: cs.primary),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Catatan pribadi',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      NoteEditorPage(country: country),
                                ),
                              ),
                              child: const Text('Edit'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          wish.note.isEmpty
                              ? 'Belum ada catatan. Tulis rencana, budget, atau alasanmu ingin ke sini.'
                              : wish.note,
                        ),
                        const SizedBox(height: 4),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Sudah dikunjungi'),
                          value: wish.visited,
                          onChanged: (v) => wishlistController
                              .update(country.code, visited: v),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          SizedBox(
            width: 82,
            child: Text(label, style: TextStyle(color: Colors.grey.shade700)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
