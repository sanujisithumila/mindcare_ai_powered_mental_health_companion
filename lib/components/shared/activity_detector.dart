import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';

class ActivityDetector extends StatelessWidget {
  final Widget child;

  const ActivityDetector({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => _recordActivity(context),
      onPanDown: (_) => _recordActivity(context),
      onScaleStart: (_) => _recordActivity(context),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          _recordActivity(context);
          return false;
        },
        child: child,
      ),
    );
  }

  void _recordActivity(BuildContext context) {
    try {
      context.read<UserProvider>().recordActivity();
    } catch (e) {
      debugPrint('Activity recording failed: $e');
    }
  }
}


