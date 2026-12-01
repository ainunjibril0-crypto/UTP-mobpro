import 'package:flutter/material.dart';

import '../models/country.dart';
import '../services/country_api.dart';
import '../services/wishlist_store.dart';
import '../utils/format.dart';
import '../widgets/flag_image.dart';
import 'detail_page.dart';

enum _Status { loading, error, ready }

/// Halaman 1 - menampilkan daftar negara dari REST Countries API
/// dengan kondisi loading, error (+ tombol coba lagi), pencarian, dan filter.
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  static const _regions = [
    'Semua', 'Africa', 'Americas', 'Asia', 'Europe', 'Oceania',
  ];

  final _api = CountryApi();
  _Status _status = _Status.loading;
  String _error = '';
  List<Country> _all = [];
  String _query = '';
  String _region = 'Semua';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _status = _Status.loading);
    try {
      final data = await _api.fetchCountries();
      if (!mounted) return;
      setState(() {
        _all = data;
        _status = _Status.ready;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _status = _Status.error;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Terjadi kesalahan yang tidak terduga.';
        _status = _Status.error;
      });
    }
  }

  List<Country> get _filtered {
    final q = _query.trim().toLowerCase();
    return _all.where((c) {
      final okRegion = _region == 'Semua' || c.region == _region;
      final okQuery = q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.capital.toLowerCase().contains(q);
      return okRegion && okQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Atlas Mimpi')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Cari negara atau ibu kota…',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE5E1D6)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE5E1D6)),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _regions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final r = _regions[i];
                return ChoiceChip(
                  label: Text(r == 'Semua' ? r : regionId(r)),
                  selected: _region == r,
                  onSelected: (_) => setState(() => _region = r),
                );
              },
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_status) {
      case _Status.loading:
        return const Center(child: CircularProgressIndicator());
      case _Status.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off, size: 56, color: Colors.grey),
                const SizedBox(height: 12),
                Text(
                  _error,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        );
      case _Status.ready:
        final list = _filtered;
        if (list.isEmpty) {
          return const Center(child: Text('Tidak ada negara yang cocok.'));
        }
        return RefreshIndicator(
          onRefresh: _load,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) => _CountryTile(country: list[i]),
          ),
        );
    }
  }
}

class _CountryTile extends StatelessWidget {
  final Country country;
  const _CountryTile({required this.country});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailPage(country: country)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              FlagImage(url: country.flagUrl, width: 64, height: 44),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      country.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${country.capital} • ${regionId(country.region)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
              ListenableBuilder(
                listenable: wishlistController,
                builder: (context, _) {
                  final saved = wishlistController.contains(country.code);
                  return IconButton(
                    tooltip: saved ? 'Hapus dari impian' : 'Simpan ke impian',
                    icon: Icon(
                      saved ? Icons.bookmark : Icons.bookmark_border,
                      color: saved ? Theme.of(context).colorScheme.primary : null,
                    ),
                    onPressed: () => wishlistController.toggle(country),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
