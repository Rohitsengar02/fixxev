import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: const String.fromEnvironment(
        'API_URL',
        defaultValue: 'http://localhost:5001/api/',
      ),
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  // --- Services ---
  Future<List<dynamic>> getServices() async {
    try {
      final response = await _dio.get('services');
      return response.data;
    } catch (e) {
      throw Exception('Failed to load services: $e');
    }
  }

  // --- Team ---
  Future<List<dynamic>> getTeam() async {
    try {
      final response = await _dio.get('team');
      return response.data;
    } catch (e) {
      throw Exception('Failed to load team: $e');
    }
  }

  // --- Products ---
  Future<List<dynamic>> getProducts() async {
    try {
      final response = await _dio.get('products');
      return response.data;
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  // --- Blogs ---
  Future<List<dynamic>> getBlogs() async {
    try {
      final response = await _dio.get('blog');
      return response.data;
    } catch (e) {
      throw Exception('Failed to load blogs: $e');
    }
  }

  // --- Page Content ---
  Future<Map<String, dynamic>> getPageContent(String pageName) async {
    try {
      final response = await _dio.get('page-content/$pageName');
      final content = response.data['content'];
      if (content != null) {
        return (content as Map).cast<String, dynamic>();
      }
      return {};
    } catch (e) {
      return {};
    }
  }

  // --- Leads ---
  Future<bool> submitLead(Map<String, dynamic> leadData) async {
    try {
      final response = await _dio.post('leads', data: leadData);
      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // --- Settings ---
  Future<Map<String, dynamic>> getSettings() async {
    try {
      final response = await _dio.get('settings');
      if (response.data != null) {
        return (response.data as Map).cast<String, dynamic>();
      }
      return {};
    } catch (e) {
      return {};
    }
  }

  // --- About Sections ---
  Future<List<dynamic>> getAboutSections() async {
    try {
      final response = await _dio.get('about-sections');
      return response.data;
    } catch (e) {
      return [];
    }
  }

  // --- Franchise Types ---
  Future<List<dynamic>> getFranchiseTypes() async {
    try {
      final response = await _dio.get('franchise-types');
      return response.data;
    } catch (e) {
      return [];
    }
  }

  // --- CKD Features ---
  Future<List<dynamic>> getCKDFeatures() async {
    try {
      final response = await _dio.get('ckd-features');
      return response.data;
    } catch (e) {
      return [];
    }
  }

  // --- Users ---
  Future<Map<String, dynamic>> syncUser(Map<String, dynamic> userData) async {
    try {
      final response = await _dio.post('users/sync', data: userData);
      return response.data;
    } catch (e) {
      throw Exception('Failed to sync user: $e');
    }
  }

  // --- Vehicles ---
  Future<List<dynamic>> getVehicles(String userId) async {
    try {
      final response = await _dio.get('vehicles/user/$userId');
      return response.data;
    } catch (e) {
      throw Exception('Failed to load vehicles: $e');
    }
  }

  Future<Map<String, dynamic>> addVehicle(
    Map<String, dynamic> vehicleData,
  ) async {
    try {
      final response = await _dio.post('vehicles', data: vehicleData);
      return response.data;
    } catch (e) {
      throw Exception('Failed to add vehicle: $e');
    }
  }

  Future<Map<String, dynamic>> updateVehicle(
    String vehicleId,
    Map<String, dynamic> vehicleData,
  ) async {
    try {
      final response = await _dio.put('vehicles/$vehicleId', data: vehicleData);
      return response.data;
    } catch (e) {
      throw Exception('Failed to update vehicle: $e');
    }
  }

  Future<void> deleteVehicle(String vehicleId) async {
    try {
      await _dio.delete('vehicles/$vehicleId');
    } catch (e) {
      throw Exception('Failed to delete vehicle: $e');
    }
  }

  // --- KYC ---
  Future<Map<String, dynamic>> submitKyc(Map<String, dynamic> kycData) async {
    try {
      final response = await _dio.post('kyc', data: kycData);
      return response.data;
    } catch (e) {
      throw Exception('Failed to submit KYC: $e');
    }
  }

  Future<List<dynamic>> getKycStatus(String userId) async {
    try {
      final response = await _dio.get('kyc/user/$userId');
      return response.data;
    } catch (e) {
      throw Exception('Failed to fetch KYC status: $e');
    }
  }

  // --- Upload ---
  Future<String> uploadImage(XFile file) async {
    try {
      final bytes = await file.readAsBytes();
      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(
          bytes,
          filename: file.name,
          contentType: MediaType('image', file.name.split('.').last),
        ),
      });

      final response = await _dio.post('upload', data: formData);
      return response.data['url'];
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }
}
