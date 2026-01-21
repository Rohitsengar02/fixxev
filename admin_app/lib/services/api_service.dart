import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/franchise_model.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    // Safely get base URL with fallback
    String baseUrl = 'http://localhost:5001/api';
    try {
      baseUrl = dotenv.env['API_URL'] ?? 'http://localhost:5001/api';
    } catch (e) {
      // dotenv not initialized, use default
      print('Using default API URL: $baseUrl');
    }

    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Add auth interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );
  }

  // Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', response.data['token']);
      await prefs.setString('admin_name', response.data['name'] ?? 'Admin');
      await prefs.setString('admin_email', response.data['email']);

      return response.data;
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw Exception(e.response!.data['message'] ?? 'Login failed');
      }
      throw Exception('Login failed: $e');
    }
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Get all franchises
  Future<List<FranchiseModel>> getFranchises() async {
    try {
      final response = await _dio.get('/franchises');
      final List data = response.data;
      return data.map((e) => FranchiseModel.fromJson(e)).toList();
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw Exception(
          e.response!.data['message'] ?? 'Failed to load franchises',
        );
      }
      throw Exception('Failed to load franchises: $e');
    }
  }

  // Update franchise
  Future<void> updateFranchise(String id, Map<String, dynamic> data) async {
    try {
      await _dio.put('/franchises/$id', data: data);
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw Exception(
          e.response!.data['message'] ?? 'Failed to update franchise',
        );
      }
      throw Exception('Failed to update franchise: $e');
    }
  }

  // Delete franchise
  Future<void> deleteFranchise(String id) async {
    try {
      await _dio.delete('/franchises/$id');
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw Exception(
          e.response!.data['message'] ?? 'Failed to delete franchise',
        );
      }
      throw Exception('Failed to delete franchise: $e');
    }
  }

  // Get all users
  Future<List<dynamic>> getUsers() async {
    try {
      final response = await _dio.get('/users');
      return response.data;
    } catch (e) {
      throw Exception('Failed to load users: $e');
    }
  }

  // Get user by UID
  Future<Map<String, dynamic>> getUserById(String uid) async {
    try {
      final response = await _dio.get('/users/$uid');
      return response.data;
    } catch (e) {
      throw Exception('Failed to load user details: $e');
    }
  }

  // Get all KYC records
  Future<List<dynamic>> getKycRecords() async {
    try {
      final response = await _dio.get('/kyc');
      return response.data;
    } catch (e) {
      throw Exception('Failed to load KYC records: $e');
    }
  }

  // Get KYC history for a specific user
  Future<List<dynamic>> getKycByUserId(String userId) async {
    try {
      final response = await _dio.get('/kyc/user/$userId');
      return response.data;
    } catch (e) {
      throw Exception('Failed to load user KYC history: $e');
    }
  }

  // Verify or Reject KYC
  Future<void> verifyKyc(
    String kycId,
    String status, {
    String? rejectionReason,
  }) async {
    try {
      await _dio.put(
        '/kyc/$kycId/verify',
        data: {'status': status, 'rejectionReason': rejectionReason},
      );
    } catch (e) {
      throw Exception('Failed to update KYC status: $e');
    }
  }
}
