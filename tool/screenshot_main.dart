// Entry point used only to capture README screenshots on web.
// Usage: flutter build web -t tool/screenshot_main.dart, then open
// index.html?screen=home|group|add|settle|friends|activity|dark|detail
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:splitly/core/theme/app_theme.dart';
import 'package:splitly/features/activity/activity_screen.dart';
import 'package:splitly/features/expense/add_expense_screen.dart';
import 'package:splitly/features/expense/expense_detail_sheet.dart';
import 'package:splitly/features/group/create_group_screen.dart';
import 'package:splitly/features/group/group_detail_screen.dart';
import 'package:splitly/features/home/friends_screen.dart';
import 'package:splitly/features/home/home_shell.dart';
import 'package:splitly/features/settle/settle_up_screen.dart';
import 'package:splitly/state/app_state.dart';

void main() {
  final screen = Uri.base.queryParameters['screen'] ?? 'home';
  final state = AppState();
  if (screen == 'dark') state.toggleTheme();
  runApp(ChangeNotifierProvider.value(
    value: state,
    child: _ScreenshotApp(screen: screen),
  ));
}

class _ScreenshotApp extends StatelessWidget {
  const _ScreenshotApp({required this.screen});

  final String screen;

  @override
  Widget build(BuildContext context) {
    final mode = context.select<AppState, ThemeMode>((s) => s.themeMode);
    final Widget home = switch (screen) {
      'group' => const GroupDetailScreen(groupId: 'g_trip'),
      'add' => const AddExpenseScreen(
          initialGroupId: 'g_office',
          initialTitle: 'Pizza night',
          initialAmount: 3600,
        ),
      'settle' => const SettleUpScreen(),
      'friends' => const Scaffold(body: FriendsScreen()),
      'activity' => const Scaffold(body: ActivityScreen()),
      'create' => const CreateGroupScreen(),
      'detail' => const _DetailHost(),
      _ => const HomeShell(),
    };
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      home: home,
    );
  }
}

class _DetailHost extends StatefulWidget {
  const _DetailHost();

  @override
  State<_DetailHost> createState() => _DetailHostState();
}

class _DetailHostState extends State<_DetailHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => showExpenseDetail(context, 'e1'));
  }

  @override
  Widget build(BuildContext context) =>
      const GroupDetailScreen(groupId: 'g_trip');
}
