import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/food.dart';

class ApiService {

  static Future<List<Food>> fetchFoods() async {

    try {

      final response = await http.get(
        Uri.parse('https://www.themealdb.com/api/json/v1/1/search.php?s='),
      );

      if (response.statusCode == 200) {

        final data = jsonDecode(response.body);

        List meals = data['meals'];

        return meals.map((e) => Food.fromJson(e)).toList();

      } else {
        throw Exception("Failed to load foods");
      }

    } catch (e) {
      throw Exception("Network Error");
    }

  }
}