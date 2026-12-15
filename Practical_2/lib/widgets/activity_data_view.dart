import 'package:flutter/material.dart';

import '../data/activity_store.dart';
import '../models/activity.dart';

/// The future lives in ActivityStore; rebuilding never starts a new SQL query.
class ActivityDataView extends StatelessWidget {
  const ActivityDataView({
    super.key,
    required this.store,
    required this.dataBuilder,
    this.emptyBuilder,
  });

  final ActivityStore store;
  final Widget Function(BuildContext, List<Activity>) dataBuilder;
  final WidgetBuilder? emptyBuilder;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => FutureBuilder<List<Activity>>(
        future: store.activitiesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              key: ValueKey('activities-loading'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Loading activities...'),
                ],
              ),
            );
          }
          if (snapshot.hasError) {
            return Center(
              key: const ValueKey('activities-error'),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 40),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load activities. Please try again.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () async {
                        try {
                          await store.refresh();
                        } catch (_) {
                          // FutureBuilder presents the new error and keeps Retry.
                        }
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          final records = snapshot.data ?? const <Activity>[];
          if (records.isEmpty && emptyBuilder != null) {
            return KeyedSubtree(
              key: const ValueKey('activities-empty'),
              child: emptyBuilder!(context),
            );
          }
          return KeyedSubtree(
            key: const ValueKey('activities-data'),
            child: dataBuilder(context, records),
          );
        },
      ),
    );
  }
}
