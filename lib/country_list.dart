import 'dart:convert';
import 'package:http/http.dart' as http;

Future<List<String>> fetchCountries() async {
  const fallbackCountries = [
    'India',
    'United States',
    'United Kingdom',
    'Canada',
    'Australia',
  ];

  try {
    final uri = Uri.parse('https://restcountries.com/v3.1/all?fields=name');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
      final countries = data
          .map((c) => (c['name']?['common'] ?? '').toString())
          .where((name) => name.isNotEmpty)
          .toList()
        ..sort();
      return countries;
    } else {
      print('REST Countries HTTP ${response.statusCode}: ${response.body}');
      return fallbackCountries;
    }
  } catch (e) {
    print('Error fetching countries: $e');
    return fallbackCountries;
  }
}