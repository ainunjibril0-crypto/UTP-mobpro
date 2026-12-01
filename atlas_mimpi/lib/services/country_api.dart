import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/country.dart';

/// Error sederhana dengan pesan yang ramah untuk ditampilkan ke pengguna.
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

class CountryApi {
  // Public REST API (tanpa API key). Parameter `fields` membatasi data
  // yang dikirim supaya respons ringan.
  static final Uri _endpoint = Uri.parse(
    'https://restcountries.com/v3.1/all'
    '?fields=name,cca3,flags,capital,region,population,area,languages,currencies',
  );

  /// Mengambil seluruh negara, diurutkan berdasarkan nama.
  Future<List<Country>> fetchCountries() async {
    try {
      final res =
          await http.get(_endpoint).timeout(const Duration(seconds: 20));

      if (res.statusCode != 200) {
        throw ApiException('Server membalas dengan kode ${res.statusCode}.');
      }

      final data = jsonDecode(res.body) as List<dynamic>;
      final list = data
          .map((e) => Country.fromApi(e as Map<String, dynamic>))
          .where((c) => c.code.isNotEmpty)
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      return list;
    } on SocketException {
      throw const ApiException('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw const ApiException('Koneksi terlalu lama, coba lagi.');
    } on FormatException {
      throw const ApiException('Format data dari server tidak dikenali.');
    } on http.ClientException {
      throw const ApiException('Tidak dapat terhubung. Periksa koneksi internet.');
    }
  }
}
