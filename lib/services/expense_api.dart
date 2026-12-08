
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ExpenseApi {
  static const String baseUrl = 'http://127.0.0.1:8000/api/';
  static const String tokenKey = 'access_token';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
  }

  static Future<Map<String, String>> authHeaders() async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Please log in first');
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<void> register(
    String username,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('${baseUrl}auth/register/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Registration failed: ${response.body}');
    }
  }

  static Future<void> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('${baseUrl}auth/login/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await saveToken(data['access']);
    } else {
      throw Exception('Login failed: ${response.body}');
    }
  }

  // EXPENSE FUNCTIONS

  static Future<List<Map<String, dynamic>>> getExpenses() async {
    final response = await http.get(
      Uri.parse('${baseUrl}expenses/'),
      headers: await authHeaders(),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    }

    throw Exception('Failed to load expenses: ${response.body}');
  }

  static Future<void> addExpense(
    String title,
    String category,
    double amount,
  ) async {
    final response = await http.post(
      Uri.parse('${baseUrl}expenses/'),
      headers: await authHeaders(),
      body: jsonEncode({
        'title': title,
        'category': category,
        'amount': amount,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to add expense: ${response.body}');
    }
  }

  static Future<void> updateExpense(
    int id,
    String title,
    String category,
    double amount,
  ) async {
    final response = await http.put(
      Uri.parse('${baseUrl}expenses/$id/'),
      headers: await authHeaders(),
      body: jsonEncode({
        'title': title,
        'category': category,
        'amount': amount,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update expense: ${response.body}');
    }
  }

  static Future<void> deleteExpense(int id) async {
    final response = await http.delete(
      Uri.parse('${baseUrl}expenses/$id/'),
      headers: await authHeaders(),
    );

    if (response.statusCode != 204) {
      throw Exception('Failed to delete expense: ${response.body}');
    }
  }

  // INCOME FUNCTIONS

  static Future<List<Map<String, dynamic>>> getIncome() async {
    final response = await http.get(
      Uri.parse('${baseUrl}income/'),
      headers: await authHeaders(),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    }

    throw Exception('Failed to load income: ${response.body}');
  }

  static Future<void> addIncome(
    String title,
    String category,
    double amount,
  ) async {
    final response = await http.post(
      Uri.parse('${baseUrl}income/'),
      headers: await authHeaders(),
      body: jsonEncode({
        'title': title,
        'category': category,
        'amount': amount,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to add income: ${response.body}');
    }
  }

  static Future<void> updateIncome(
    int id,
    String title,
    String category,
    double amount,
  ) async {
    final response = await http.put(
      Uri.parse('${baseUrl}income/$id/'),
      headers: await authHeaders(),
      body: jsonEncode({
        'title': title,
        'category': category,
        'amount': amount,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update income: ${response.body}');
    }
  }

  static Future<void> deleteIncome(int id) async {
    final response = await http.delete(
      Uri.parse('${baseUrl}income/$id/'),
      headers: await authHeaders(),
    );

    if (response.statusCode != 204) {
      throw Exception('Failed to delete income: ${response.body}');
    }
  }

  // PROFILE FUNCTIONS

  static Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(
      Uri.parse('${baseUrl}profile/'),
      headers: await authHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Failed to load profile: ${response.body}');
  }

  static Future<void> updateStartingBalance(double amount) async {
    final response = await http.put(
      Uri.parse('${baseUrl}profile/'),
      headers: await authHeaders(),
      body: jsonEncode({
        'starting_balance': amount,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to update starting balance: ${response.body}',
      );
    }
  }
}
