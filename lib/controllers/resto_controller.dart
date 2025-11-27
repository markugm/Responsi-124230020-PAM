import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';
import '../models/resto_model.dart';

class RestoController extends ChangeNotifier {
  final String _baseUrl = 'https://restaurant-api.dicoding.dev';
  List<Resto> _resto = [];
  List<Resto> _filteredResto = [];
  bool _isLoading = false;

  final Box<Resto> _favBox = Hive.box<Resto>('favorites');

  List<Resto> get resto => _filteredResto;
  bool get isLoading => _isLoading;
  List<Resto> get favorites => _favBox.values.toList();

  // --- REVISI LOGIKA GENRE ---
  List<String> get categories {
    if (_resto.isEmpty) return ["All"];

    // 1. Ambil semua string genre, gabung, lalu pisahkan berdasarkan koma
    Set<String> uniqueCategory = {};
    for (var resto in _resto) {
      // Misal: "Horror, Mystery" -> Jadi ["Horror", "Mystery"]
      List<String> splitCategory = resto.category
          .split(',')
          .map((e) => e.trim())
          .toList();
      uniqueCategory.addAll(splitCategory);
    }

    // 2. Urutkan alphabet
    List<String> sortedCategory = uniqueCategory.toList()..sort();

    // 3. Tambahkan "All" di depan
    sortedCategory.insert(0, "All");

    return sortedCategory;
  }

  String _selectedCategory = "All";
  String get selectedCategory => _selectedCategory;

  //endpoint dinamis
  Future<void> fetchResto(String endpoint) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/$endpoint?limit=20'),
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        List results;
        if (jsonResponse is List) {
          results = jsonResponse;
        } else if (jsonResponse is Map && jsonResponse['restaurants'] != null) {
          results = jsonResponse['restaurants'];
        } else {
          throw Exception('Unexpected API response format');
        }
        _resto = results.map((e) => Resto.fromJson(e)).toList();
        _filteredResto = _resto;
      } else {
        throw Exception('Gagal memuat data dari API: ${response.statusCode}');
      }
    } catch (e) {
      print("Error fetching resto: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  // Future<void> fetchResto() async {
  //   _isLoading = true;
  //   notifyListeners();

  //   try {
  //     final uri = Uri.parse('https://restaurant-api.dicoding.dev/');
  //     final response = await http.get(uri);

  //     if (response.statusCode == 200) {
  //       List<dynamic> data = json.decode(response.body);
  //       _resto = data.map((json) => Resto.fromJson(json)).toList();
  //       _filteredResto = _resto;
  //     } else {
  //       print("Gagal fetch: ${response.statusCode}");
  //     }
  //   } catch (e) {
  //     print("Error fetching movies: $e");
  //   }

  //   _isLoading = false;
  //   notifyListeners();
  // }

  // --- REVISI LOGIKA FILTER ---
  void filterByCategory(String category) {
    _selectedCategory = category;
    if (category == "All") {
      _filteredResto = _resto;
    } else {
      // Cek apakah genre film MENGANDUNG kata yang dipilih
      // Misal pilih "Horror", maka "Horror, Mystery" akan tetap muncul
      _filteredResto = _resto.where((m) {
        List<String> restoCategory = m.category
            .split(',')
            .map((e) => e.trim())
            .toList();
        return restoCategory.contains(category);
      }).toList();
    }
    notifyListeners();
  }

  bool isFavorite(Resto resto) {
    return _favBox.containsKey(resto.id);
  }

  void toggleFavorite(Resto resto) {
    if (_favBox.containsKey(resto.id)) {
      _favBox.delete(resto.id);
    } else {
      _favBox.put(resto.id, resto);
    }
    notifyListeners();
  }
}
