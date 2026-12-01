import 'country.dart';

/// Satu entri "destinasi impian": data negara + catatan pribadi + status.
class Wish {
  final Country country;
  final String note;
  final bool visited;
  final DateTime addedAt;

  const Wish({
    required this.country,
    this.note = '',
    this.visited = false,
    required this.addedAt,
  });

  Wish copyWith({String? note, bool? visited}) => Wish(
        country: country,
        note: note ?? this.note,
        visited: visited ?? this.visited,
        addedAt: addedAt,
      );

  factory Wish.fromJson(Map<String, dynamic> j) => Wish(
        country: Country.fromStored(j['country'] as Map<String, dynamic>),
        note: (j['note'] ?? '') as String,
        visited: (j['visited'] ?? false) as bool,
        addedAt: DateTime.parse(j['addedAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'country': country.toJson(),
        'note': note,
        'visited': visited,
        'addedAt': addedAt.toIso8601String(),
      };
}
