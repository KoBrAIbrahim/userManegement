import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

/// Provider for managing users with search, filtering, and pagination
class UserProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  // Current page users from server
  List<User> _currentPageUsers = [];



  // Loading states
  bool _isLoading = false;
  bool _hasError = false;
  String _errorMessage = '';

  // Search
  String _searchQuery = '';

  // Pagination
  int _currentPage = 1;
  final int _usersPerPage = 10;
  int _totalPages = 1;

  // Getters
  List<User> get allUsers => _currentPageUsers;
  List<User> get displayedUsers => _currentPageUsers;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get usersPerPage => _usersPerPage;
  bool get hasNextPage => _currentPage < _totalPages;
  bool get hasPreviousPage => _currentPage > 1;

  /// Get blocked users from current page
  List<User> get blockedUsers {
    return displayedUsers.where((user) => user.isBlocked).toList();
  }

  /// Get unblocked users from current page
  List<User> get unblockedUsers {
    return displayedUsers.where((user) => !user.isBlocked).toList();
  }



  /// Fetch users with server-side pagination
  Future<void> fetchUsers({int page = 1}) async {
    print('UserProvider: Starting to fetch users for page $page...'); // Debug
    _isLoading = true;
    _hasError = false;
    notifyListeners();

    try {
      final paginatedResponse = await _apiService.fetchUsers(
        page: page, 
        limit: _usersPerPage,
        searchQuery: _searchQuery.isNotEmpty ? _searchQuery : null,
      );
      
      _currentPageUsers = paginatedResponse.data;
      _currentPage = paginatedResponse.currentPage;
      _totalPages = paginatedResponse.totalPages;
      
      print('UserProvider: Fetched ${_currentPageUsers.length} users for page $page'); // Debug
      print('UserProvider: Page $_currentPage/$_totalPages'); // Debug
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('UserProvider: Error occurred: $e'); // Debug
      _hasError = true;
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search users - triggers a new fetch with search query
  void searchUsers(String query) {
    _searchQuery = query;
    // Reset to first page when searching
    fetchUsers(page: 1);
  }

  /// Go to next page
  void nextPage() {
    if (hasNextPage) {
      fetchUsers(page: _currentPage + 1);
    }
  }

  /// Go to previous page
  void previousPage() {
    if (hasPreviousPage) {
      fetchUsers(page: _currentPage - 1);
    }
  }

  /// Go to specific page
  void goToPage(int page) {
    if (page >= 1 && page <= _totalPages) {
      fetchUsers(page: page);
    }
  }

  /// Clear search
  void clearSearch() {
    _searchQuery = '';
    fetchUsers(page: 1);
  }

  /// Toggle user blocked status
  Future<void> toggleUserBlockStatus(User user) async {
    try {
      final updatedUser = await _apiService.updateUserBlockStatus(
        user.id,
        !user.isBlocked,
      );

      // Update user in current page
      final index = _currentPageUsers.indexWhere((u) => u.id == user.id);
      if (index != -1) {
        _currentPageUsers[index] = updatedUser;
        notifyListeners();
      }
    } catch (e) {
      // Handle error - could show a snackbar in the UI
      debugPrint('Error toggling user block status: $e');
    }
  }

  /// Block a user via API call
  Future<void> blockUser(User user) async {
    try {
      // Call API to block user - server will set the timestamp
      final updatedUser = await _apiService.updateUserBlockStatus(
        user.id,
        true,
      );

      // Update user in current page
      final index = _currentPageUsers.indexWhere((u) => u.id == user.id);
      if (index != -1) {
        _currentPageUsers[index] = updatedUser;
        notifyListeners();
      }
    } catch (e) {
      // Handle error - could show a snackbar in the UI
      debugPrint('Error blocking user: $e');
      // You might want to show an error message to the user here
      rethrow; // Re-throw to let the UI handle it
    }
  }

  /// Unblock a user via API call
  Future<void> unblockUser(User user) async {
    try {
      // Call API to unblock user - server will set blockedAt to null
      final updatedUser = await _apiService.updateUserBlockStatus(
        user.id,
        false,
      );

      // Update user in current page
      final index = _currentPageUsers.indexWhere((u) => u.id == user.id);
      if (index != -1) {
        _currentPageUsers[index] = updatedUser;
        notifyListeners();
      }
    } catch (e) {
      // Handle error - could show a snackbar in the UI
      debugPrint('Error unblocking user: $e');
      // You might want to show an error message to the user here
      rethrow; // Re-throw to let the UI handle it
    }
  }

  /// Update user data via API call
  Future<void> updateUser(User user) async {
    try {
      // Call API to update user
      final updatedUser = await _apiService.updateUser(user);

      // Update user in current page
      final index = _currentPageUsers.indexWhere((u) => u.id == user.id);
      if (index != -1) {
        _currentPageUsers[index] = updatedUser;
        notifyListeners();
      }
    } catch (e) {
      // Handle error - could show a snackbar in the UI
      debugPrint('Error updating user: $e');
      // You might want to show an error message to the user here
      rethrow; // Re-throw to let the UI handle it
    }
  }

  /// Delete user via API call
  Future<void> deleteUser(User user) async {
    try {
      // Call API to delete user
      await _apiService.deleteUser(user.id);

      // Remove user from current page and refresh the page
      _currentPageUsers.removeWhere((u) => u.id == user.id);
      
      // If the current page becomes empty, go to previous page
      if (_currentPageUsers.isEmpty && _currentPage > 1) {
        fetchUsers(page: _currentPage - 1);
      } else {
        notifyListeners();
      }
    } catch (e) {
      // Handle error - could show a snackbar in the UI
      debugPrint('Error deleting user: $e');
      // You might want to show an error message to the user here
      rethrow; // Re-throw to let the UI handle it
    }
  }

  /// Create new user via API call
  Future<void> createUser(User user) async {
    try {
      // Call API to create user
      await _apiService.createUser(user);

      // Refresh the current page to show the new user
      await fetchUsers(page: 1); // Go to first page to see the new user
    } catch (e) {
      // Handle error - could show a snackbar in the UI
      debugPrint('Error creating user: $e');
      // You might want to show an error message to the user here
      rethrow; // Re-throw to let the UI handle it
    }
  }

  /// Refresh users
  Future<void> refreshUsers() async {
    await fetchUsers(page: _currentPage);
  }
}
