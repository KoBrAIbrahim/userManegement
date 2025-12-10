// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'User Management';

  @override
  String get blocked => 'Blocked';

  @override
  String get unblocked => 'Unblocked';

  @override
  String get searchUsers => 'Search users...';

  @override
  String get noUsersFound => 'No users found';

  @override
  String get age => 'Age';

  @override
  String get years => 'years';

  @override
  String get blockUser => 'Block User';

  @override
  String get unblockUser => 'Unblock User';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Error loading data';

  @override
  String get retry => 'Retry';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get language => 'Language';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String pageOf(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get userBlockedSuccess => 'User blocked successfully';

  @override
  String get userUnblockedSuccess => 'User unblocked successfully';

  @override
  String get editUser => 'Edit User';

  @override
  String get deleteUser => 'Delete User';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get name => 'Name';

  @override
  String get photoUrl => 'Photo URL';

  @override
  String get userUpdatedSuccess => 'User updated successfully';

  @override
  String get userDeletedSuccess => 'User deleted successfully';

  @override
  String get confirmDelete => 'Are you sure you want to delete this user?';

  @override
  String get confirmDeleteTitle => 'Delete User';

  @override
  String get addUser => 'Add User';

  @override
  String get addNewUser => 'Add New User';

  @override
  String get userCreatedSuccess => 'User created successfully';
}
