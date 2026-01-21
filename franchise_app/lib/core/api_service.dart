import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/franchise_model.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    // Load from .env
    String baseUrl = dotenv.env['API_URL'] ?? 'http://localhost:5001/api';

    // Auto-adjust for Android Emulator if on localhost and not web
    if (!kIsWeb && baseUrl.contains('localhost')) {
      if (Platform.isAndroid) {
        baseUrl = baseUrl.replaceFirst('localhost', '10.0.2.2');
      }
    }

    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('franchise_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          return handler.next(e);
        },
      ),
    );
  }

  // Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/franchises/login',
        data: {'email': email, 'password': password},
      );

      final token = response.data['token'];
      final franchise = response.data['franchise'];
      final id = franchise['id'];
      final name = franchise['name'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('franchise_token', token);
      await prefs.setString('franchise_id', id);
      await prefs.setString('franchise_name', name);

      return response.data;
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw Exception(e.response!.data['message'] ?? 'Login failed');
      }
      throw Exception('Login failed: $e');
    }
  }

  // Google Login
  Future<Map<String, dynamic>> googleLogin(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/franchises/google-login', data: data);

      final token = response.data['token'];
      final franchise = response.data['franchise'];
      final id = franchise['id'];
      final name = franchise['name'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('franchise_token', token);
      await prefs.setString('franchise_id', id);
      await prefs.setString('franchise_name', name);

      return response.data;
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw Exception(e.response!.data['message'] ?? 'Google Login failed');
      }
      throw Exception('Google Login failed: $e');
    }
  }

  // Register
  Future<Map<String, dynamic>> registerFranchise(
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _dio.post('/franchises/register', data: data);

      if (response.data['token'] != null) {
        final token = response.data['token'];
        final franchise = response.data['franchise'];
        final id = franchise['id'];
        final name = franchise['name'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('franchise_token', token);
        await prefs.setString('franchise_id', id);
        if (name != null) await prefs.setString('franchise_name', name);
      }
      return response.data;
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw Exception(e.response!.data['message'] ?? 'Registration failed');
      }
      throw Exception('Registration failed: $e');
    }
  }

  Future<FranchiseModel> getProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getString('franchise_id');
      return FranchiseModel(
        id: id ?? '',
        name: prefs.getString('franchise_name') ?? '',
        ownerName: '',
        location: '',
        technicianCount: 0,
        rating: 0,
        status: 'Active',
        email: '',
      );
    } catch (e) {
      throw Exception('Failed to load profile: $e');
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Upload File (Returns URL)
  Future<String> uploadFile(List<int> bytes, String filename) async {
    try {
      FormData formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(bytes, filename: filename),
      });
      final response = await _dio.post('/upload', data: formData);
      return response.data['url'];
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw Exception(e.response!.data['message'] ?? 'Upload failed');
      }
      throw Exception('Upload failed: $e');
    }
  }

  // Update Franchise (for Step 3, 4, etc.)
  Future<void> updateFranchise(String id, Map<String, dynamic> data) async {
    try {
      await _dio.put('/franchises/$id', data: data);
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw Exception(e.response!.data['message'] ?? 'Update failed');
      }
      throw Exception('Update failed: $e');
    }
  }
}
