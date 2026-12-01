/// Model data negara. Bisa dibuat dari respons REST Countries API
/// ([Country.fromApi]) maupun dari data yang tersimpan di lokal
/// ([Country.fromStored]).
class Country {
  final String code; // kode negara 3 huruf (cca3), dipakai sebagai ID
  final String name;
  final String officialName;
  final String flagUrl;
  final String region;
  final String capital;
  final int population;
  final double area;
  final List<String> languages;
  final List<String> currencies;

  const Country({
    required this.code,
    required this.name,
    required this.officialName,
    required this.flagUrl,
    required this.region,
    required this.capital,
    required this.population,
    required this.area,
    required this.languages,
    required this.currencies,
  });

  /// Parsing JSON dari endpoint `GET /v3.1/all`.
  factory Country.fromApi(Map<String, dynamic> j) {
    final name = (j['name'] as Map<String, dynamic>?) ?? const {};
    final flags = (j['flags'] as Map<String, dynamic>?) ?? const {};
    final caps = (j['capital'] as List?)?.map((e) => e.toString()).toList();
    final langs = (j['languages'] as Map<String, dynamic>?) ?? const {};
    final curr = (j['currencies'] as Map<String, dynamic>?) ?? const {};

    return Country(
      code: (j['cca3'] ?? '').toString(),
      name: (name['common'] ?? 'Tanpa nama').toString(),
      officialName: (name['official'] ?? '').toString(),
      flagUrl: (flags['png'] ?? '').toString(),
      region: (j['region'] ?? '-').toString(),
      capital: (caps == null || caps.isEmpty) ? '-' : caps.join(', '),
      population: (j['population'] as num?)?.toInt() ?? 0,
      area: (j['area'] as num?)?.toDouble() ?? 0,
      languages: langs.values.map((e) => e.toString()).toList(),
      currencies: curr.values.map((v) {
        final m = v as Map<String, dynamic>;
        final symbol = m['symbol'];
        return symbol == null ? '${m['name']}' : '${m['name']} ($symbol)';
      }).toList(),
    );
  }

  /// Parsing JSON dari penyimpanan lokal (format sendiri, lebih datar).
  factory Country.fromStored(Map<String, dynamic> j) {
    return Country(
      code: j['code'] as String,
      name: j['name'] as String,
      officialName: j['officialName'] as String,
      flagUrl: j['flagUrl'] as String,
      region: j['region'] as String,
      capital: j['capital'] as String,
      population: j['population'] as int,
      area: (j['area'] as num).toDouble(),
      languages: List<String>.from(j['languages'] as List),
      currencies: List<String>.from(j['currencies'] as List),
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'name': name,
        'officialName': officialName,
        'flagUrl': flagUrl,
        'region': region,
        'capital': capital,
        'population': population,
        'area': area,
        'languages': languages,
        'currencies': currencies,
      };
}
