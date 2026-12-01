import 'package:flutter/material.dart';

import '../models/wish.dart';
import '../services/wishlist_store.dart';
import '../utils/format.dart';
import '../widgets/flag_image.dart';
import 'detail_page.dart';
import 'note_editor_page.dart';

/// Halaman 3 - daftar destinasi impian yang tersimpan di Local Storage.
/// Geser untuk menghapus (dengan opsi batalkan), centang untuk menandai
/// sudah dikunjungi, ketuk untuk membuka detail.
class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Impianku')),
      body: ListenableBuilder(
        listenable: wishlistController,
        builder: (context, _) {
          final items = wishlistController.items;
          if (items.isEmpty) return const _EmptyState();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            children: [
              _Summary(
                total: items.length,
                visited: wishlistController.visitedCount,
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < items.length; i++) ...[
                _WishTile(wish: items[i], index: i),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final int total;
  final int visited;
  const _Summary({required this.total, required this.visited});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final progress = total == 0 ? 0.0 : visited / total;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$visited dari $total destinasi sudah dikunjungi',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: cs.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: progress, minHeight: 8),
          ),
        ],
      ),
    );
  }
}

class _WishTile extends StatelessWidget {
  final Wish wish;
  final int index;
  const _WishTile({required this.wish, required this.index});

  @override
  Widget build(BuildContext context) {
    final c = wish.country;
    return Dismissible(
      key: ValueKey(c.code),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) {
        wishlistController.remove(c.code);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('${c.name} dihapus'),
              action: SnackBarAction(
                label: 'Batalkan',
                onPressed: () => wishlistController.restore(wish, index),
              ),
            ),
          );
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => DetailPage(country: c)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    FlagImage(url: c.flagUrl, width: 56, height: 38),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Disimpan ${formatDate(wish.addedAt)}',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Checkbox(
                      value: wish.visited,
                      onChanged: (v) => wishlistController.update(
                        c.code,
                        visited: v ?? false,
                      ),
                    ),
                  ],
                ),
                if (wish.note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    wish.note,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NoteEditorPage(country: c),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(wish.note.isEmpty ? 'Tulis catatan' : 'Edit'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.travel_explore,
                size: 72, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            const Text(
              'Belum ada destinasi impian',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              'Buka tab Jelajah, lalu ketuk ikon bookmark pada negara yang ingin kamu kunjungi.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
