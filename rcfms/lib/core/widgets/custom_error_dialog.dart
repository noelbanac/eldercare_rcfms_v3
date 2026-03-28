import 'dart:io';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CustomErrorDialog extends StatefulWidget {
  final String title;
  final String message;
  final String? technicalDetails;
  final bool isNetworkError;

  const CustomErrorDialog({
    super.key,
    required this.title,
    required this.message,
    this.technicalDetails,
    this.isNetworkError = false,
  });

  /// Returns true if [error] looks like a network / connectivity problem.
  static bool isNetworkIssue(dynamic error) {
    if (error == null) return false;
    final msg = error.toString().toLowerCase();
    return error is SocketException ||
        msg.contains('socketexception') ||
        msg.contains('connection refused') ||
        msg.contains('network is unreachable') ||
        msg.contains('failed host lookup') ||
        msg.contains('no address associated with hostname') ||
        msg.contains('connection timed out') ||
        msg.contains('connection reset') ||
        msg.contains('handshakeexception') ||
        msg.contains('no internet') ||
        msg.contains('clientexception');
  }

  /// Extracts a human-readable message from the exception, or a friendly network error message.
  static String getFriendlyErrorMessage(dynamic error, {String fallback = 'An error occurred'}) {
    if (isNetworkIssue(error)) {
      return 'Unable to connect to the server. Please check your internet connection and try again.';
    }
    if (error == null) return fallback;
    return error.toString().replaceFirst('Exception: ', '').trim();
  }

  /// Helper method to show the dialog easily.
  /// Automatically detects network errors and shows a friendly no-connection UI.
  static void show(
    BuildContext context, {
    required String title,
    required String message,
    dynamic error,
  }) {
    final networkErr = isNetworkIssue(error);
    showDialog(
      context: context,
      builder: (context) => CustomErrorDialog(
        title: networkErr ? 'No Internet Connection' : title,
        message: networkErr ? getFriendlyErrorMessage(error) : message,
        technicalDetails: networkErr ? null : error?.toString().replaceFirst('Exception: ', ''),
        isNetworkError: networkErr,
      ),
    );
  }

  @override
  State<CustomErrorDialog> createState() => _CustomErrorDialogState();
}

class _CustomErrorDialogState extends State<CustomErrorDialog> {
  @override
  Widget build(BuildContext context) {
    // Check if dark mode for specific styling adjustments
    // final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        tween: Tween(begin: 0.8, end: 1.0),
        builder: (context, value, child) {
          return Transform.scale(
            scale: value,
            child: child,
          );
        },
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon Header with curve
              Container(
                padding: const EdgeInsets.symmetric(vertical: 32),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.errorSurface.withOpacity(0.1),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: Icon(
                  widget.isNetworkError
                      ? Icons.wifi_off_rounded
                      : Icons.error_rounded,
                  size: 64,
                  color: widget.isNetworkError
                      ? Colors.blueGrey
                      : AppColors.error,
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                child: Column(
                  children: [
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.message,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.5,
                          ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
