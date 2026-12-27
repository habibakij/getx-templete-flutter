import 'package:flutter/material.dart';

/// List footer: a spinner while the next page loads, or a retry button after a failure.
class LoadMoreFooter extends StatelessWidget {
  final bool hasError;
  final String retryLabel;
  final VoidCallback onRetry;

  const LoadMoreFooter({
    super.key,
    required this.hasError,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: hasError
            ? TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(retryLabel),
              )
            : const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
      ),
    );
  }
}
