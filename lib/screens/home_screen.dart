import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import '../widgets/user_card.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/empty_state_widget.dart';
import '../l10n/app_localizations.dart';
import 'add_user_screen.dart';

/// Home screen with tabs for blocked and unblocked users
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Fetch users on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().fetchUsers();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();
    final userProvider = context.watch<UserProvider>();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          // Add User button
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () => _showAddUserScreen(context),
            tooltip: l10n.addUser,
          ),
          // Language toggle
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () {
              localeProvider.toggleLocale();
            },
            tooltip: localeProvider.isArabic ? 'English' : 'العربية',
          ),
          // Theme toggle
          IconButton(
            icon: Icon(
              themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: () {
              themeProvider.toggleTheme();
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              icon: const Icon(Icons.check_circle_outline),
              text: l10n.unblocked,
            ),
            Tab(icon: const Icon(Icons.block), text: l10n.blocked),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search bar
          SearchBarWidget(
            hintText: l10n.searchUsers,
            onSearch: (query) {
              userProvider.searchUsers(query);
            },
            onClear: () {
              userProvider.clearSearch();
            },
          ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Unblocked users tab
                _buildUserList(
                  context: context,
                  users: userProvider.unblockedUsers,
                  isLoading: userProvider.isLoading,
                  hasError: userProvider.hasError,
                  onRetry: () => userProvider.fetchUsers(),
                ),

                // Blocked users tab
                _buildUserList(
                  context: context,
                  users: userProvider.blockedUsers,
                  isLoading: userProvider.isLoading,
                  hasError: userProvider.hasError,
                  onRetry: () => userProvider.fetchUsers(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserList({
    required BuildContext context,
    required List users,
    required bool isLoading,
    required bool hasError,
    required VoidCallback onRetry,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final userProvider = context.watch<UserProvider>();

    if (isLoading && users.isEmpty) {
      return LoadingIndicator(message: l10n.loading);
    }

    if (hasError) {
      return EmptyStateWidget(
        message: l10n.error,
        icon: Icons.error_outline,
        onRetry: onRetry,
        retryButtonText: l10n.retry,
      );
    }

    if (users.isEmpty) {
      return EmptyStateWidget(
        message: l10n.noUsersFound,
        icon: Icons.person_off_outlined,
      );
    }

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => userProvider.refreshUsers(),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: users.length,
              itemBuilder: (context, index) {
                return UserCard(user: users[index]);
              },
            ),
          ),
        ),
        // Pagination controls
        if (users.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Previous button
                IconButton(
                  onPressed: userProvider.hasPreviousPage
                      ? () => userProvider.previousPage()
                      : null,
                  icon: const Icon(Icons.arrow_back_ios),
                  tooltip: l10n.previous,
                ),
                // Page indicator
                Expanded(
                  child: Center(
                    child: Text(
                      l10n.pageOf(
                        userProvider.currentPage,
                        userProvider.totalPages,
                      ),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                  ),
                ),
                // Next button
                IconButton(
                  onPressed: userProvider.hasNextPage
                      ? () => userProvider.nextPage()
                      : null,
                  icon: const Icon(Icons.arrow_forward_ios),
                  tooltip: l10n.next,
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// Show add user screen
  Future<void> _showAddUserScreen(BuildContext context) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (context) => const AddUserScreen()),
    );

    // If user was successfully created, refresh the user list
    if (result == true && mounted) {
      context.read<UserProvider>().refreshUsers();
    }
  }
}
