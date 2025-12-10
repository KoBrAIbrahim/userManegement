import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/paginated_response.dart';

/// Service class to handle API calls for user data
class ApiService {
  static const String baseUrl =
      'https://69391cabc8d59937aa068756.mockapi.io/api/test';
  static const String usersEndpoint = '/users';

  /// Fetch users with pagination and optional search
  ///
  /// [page] - Page number (starts from 1)
  /// [limit] - Number of users per page (default: 10)
  /// [searchQuery] - Optional search query to filter users
  /// Returns paginated response with users and metadata
  Future<PaginatedResponse<User>> fetchUsers({int page = 1, int limit = 10, String? searchQuery}) async {
    try {
      // First, get total count by fetching all users (to simulate server pagination)
      final totalResponse = await http.get(Uri.parse('$baseUrl$usersEndpoint'));
      
      if (totalResponse.statusCode != 200) {
        throw Exception('Failed to get total users count: ${totalResponse.statusCode}');
      }
      
      final allUsers = (json.decode(totalResponse.body) as List<dynamic>)
          .map((json) => User.fromJson(json))
          .toList();
      
      // Apply search filter if provided
      final filteredUsers = searchQuery != null && searchQuery.isNotEmpty
          ? allUsers.where((user) {
              final searchLower = searchQuery.toLowerCase();
              return user.name.toLowerCase().contains(searchLower) ||
                     user.id.toLowerCase().contains(searchLower);
            }).toList()
          : allUsers;
      
      final totalItems = filteredUsers.length;
      final totalPages = (totalItems / limit).ceil();
      
      // Calculate pagination bounds
      final startIndex = (page - 1) * limit;
      final endIndex = (startIndex + limit).clamp(0, totalItems);
      
      // Get paginated slice from filtered users
      final paginatedUsers = startIndex < totalItems 
          ? filteredUsers.sublist(startIndex, endIndex)
          : <User>[];

      return PaginatedResponse<User>(
        data: paginatedUsers,
        currentPage: page,
        totalPages: totalPages,
        totalItems: totalItems,
        itemsPerPage: limit,
      );
    } catch (e) {
      throw Exception('Error fetching users: $e');
    }
  }

  /// Fetch all users (for initial load or search)
  Future<List<User>> fetchAllUsers() async {
    try {
      final url = Uri.parse('$baseUrl$usersEndpoint');
      print('Fetching users from: $url'); // Debug log

      final response = await http.get(url);
      print('Response status: ${response.statusCode}'); // Debug log
      print('Response body length: ${response.body.length}'); // Debug log

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        print('Loaded ${jsonData.length} users'); // Debug log
        return jsonData.map((json) => User.fromJson(json)).toList();
      } else {
        print('Error response body: ${response.body}'); // Debug log
        throw Exception('Failed to load users: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception: $e'); // Debug log
      throw Exception('Error fetching users: $e');
    }
  }

  /// Update user blocked status (if API supports it)
  /// This is a placeholder - adjust based on actual API
  Future<User> updateUserBlockStatus(String userId, bool isBlocked) async {
    try {
      final url = Uri.parse('$baseUrl$usersEndpoint/$userId');
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'blockedAt': isBlocked ? DateTime.now().toIso8601String() : null,
        }),
      );

      if (response.statusCode == 200) {
        return User.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to update user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating user: $e');
    }
  }

  /// Update user data (name, age, photo)
  Future<User> updateUser(User user) async {
    try {
      final url = Uri.parse('$baseUrl$usersEndpoint/${user.id}');
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(user.toJson()),
      );

      if (response.statusCode == 200) {
        return User.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to update user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating user: $e');
    }
  }

  /// Delete user
  Future<void> deleteUser(String userId) async {
    try {
      final url = Uri.parse('$baseUrl$usersEndpoint/$userId');
      final response = await http.delete(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting user: $e');
    }
  }

  /// Create new user
  Future<User> createUser(User user) async {
    try {
      final url = Uri.parse('$baseUrl$usersEndpoint');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(user.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return User.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to create user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating user: $e');
    }
  }
}
