import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../providers/user_provider.dart';
import '../l10n/app_localizations.dart';
import 'user_details_bottom_sheet.dart';
import 'success_notification.dart';

/// Reusable user card widget
class UserCard extends StatelessWidget {
  final User user;
  final bool isResponsive;

  const UserCard({super.key, required this.user, this.isResponsive = true});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final l10n = AppLocalizations.of(context)!;

    // Responsive sizing
    final cardPadding = isResponsive && screenWidth < 600 ? 12.0 : 16.0;
    final avatarRadius = isResponsive && screenWidth < 600 ? 30.0 : 40.0;
    final titleFontSize = isResponsive && screenWidth < 600 ? 16.0 : 18.0;

    return Card(
      margin: EdgeInsets.symmetric(
        horizontal: isResponsive && screenWidth < 600 ? 12.0 : 16.0,
        vertical: 8.0,
      ),
      child: InkWell(
        onTap: () => _showUserDetails(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(cardPadding),
          child: Row(
            children: [
              // User avatar
              CircleAvatar(
                radius: avatarRadius,
                backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                child: CachedNetworkImage(
                  imageUrl: _getFirebaseImageUrl(user.photo),
                  imageBuilder: (context, imageProvider) => CircleAvatar(
                    radius: avatarRadius,
                    backgroundImage: imageProvider,
                  ),
                  placeholder: (context, url) => CircularProgressIndicator(
                    strokeWidth: 2,
                    color: theme.colorScheme.primary,
                  ),
                  errorWidget: (context, url, error) => Icon(
                    Icons.person,
                    size: avatarRadius,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              SizedBox(width: cardPadding),

              // User info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: TextStyle(
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${l10n.age}: ${user.age} ${l10n.years}',
                      style: TextStyle(
                        fontSize: isResponsive && screenWidth < 600
                            ? 13.0
                            : 14.0,
                        color: theme.textTheme.bodyMedium?.color?.withOpacity(
                          0.7,
                        ),
                      ),
                    ),
                    if (user.isBlocked) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          l10n.blocked,
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.error,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Block/Unblock button
              IconButton(
                icon: Icon(
                  user.isBlocked ? Icons.lock_open : Icons.lock,
                  color: theme.colorScheme.primary,
                ),
                onPressed: () => _handleBlockToggle(context),
                tooltip: user.isBlocked ? l10n.unblockUser : l10n.blockUser,
              ),

              // Delete button
              IconButton(
                icon: Icon(
                  Icons.delete_outline,
                  color: theme.colorScheme.error,
                ),
                onPressed: () => _handleDeleteUser(context),
                tooltip: l10n.deleteUser,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Show user details in a bottom sheet
  void _showUserDetails(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return UserDetailsBottomSheet(user: user);
      },
    );
  }

  /// Handle block/unblock toggle with success message
  Future<void> _handleBlockToggle(BuildContext context) async {
    try {
      final userProvider = context.read<UserProvider>();
      final l10n = AppLocalizations.of(context)!;
      final wasBlocked = user.isBlocked;

      if (wasBlocked) {
        await userProvider.unblockUser(user);
      } else {
        await userProvider.blockUser(user);
      }

      // Show success message
      if (context.mounted) {
        SuccessSnackBar.show(
          context,
          message: wasBlocked
              ? l10n.userUnblockedSuccess
              : l10n.userBlockedSuccess,
        );
      }
    } catch (e) {
      // Show error message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  /// Handle user deletion with confirmation dialog
  Future<void> _handleDeleteUser(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // Show confirmation dialog
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.confirmDeleteTitle),
        content: Text(l10n.confirmDelete),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      try {
        final userProvider = context.read<UserProvider>();
        await userProvider.deleteUser(user);

        // Show success message
        if (context.mounted) {
          SuccessSnackBar.show(context, message: l10n.userDeletedSuccess);
        }
      } catch (e) {
        // Show error message
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    }
  }

  /// Get Firebase image URL
  /// Replace this with your actual Firebase Storage URL pattern
  String _getFirebaseImageUrl(String photoName) {
    // Example Firebase Storage URL pattern
    // Replace with your actual Firebase project details
    return 'https://firebasestorage.googleapis.com/v0/b/your-project-id.appspot.com/o/users%2F$photoName?alt=media';
  }
}
