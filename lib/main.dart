import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nested Drawer Demo")),
      // Our custom drawer widget
      drawer: const SideDrawer(),
      body: const Center(child: Text("Main Page Content")),
    );
  }
}

/// Enum = list of possible drawer pages
/// root = main drawer menu
/// settings = submenu for Settings
/// report = submenu for Report
enum DrawerPage { root, settings, report }

class SideDrawer extends StatefulWidget {
  const SideDrawer({super.key});

  @override
  State<SideDrawer> createState() => _SideDrawerState();
}

class _SideDrawerState extends State<SideDrawer> {
  // Stack to keep track of where we are (root → settings/report → ...)
  final List<DrawerPage> _stack = [DrawerPage.root];

  // Whether we are moving forward or backward (for animation)
  bool _forward = true;

  // Navigate forward into a submenu
  void _push(DrawerPage page) {
    setState(() {
      _forward = true;
      _stack.add(page);
    });
  }

  // Go back to previous menu
  void _pop() {
    if (_stack.length > 1) {
      setState(() {
        _forward = false;
        _stack.removeLast();
      });
    } else {
      Navigator.of(context).pop(); // closes drawer if already at root
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = _stack.last; // current page
    final width = page == DrawerPage.root ? 300.0 : 240.0; // root wider, submenu narrower

    return Drawer(
      width: width,
      child: SafeArea(
        // AnimatedSwitcher = smooth slide animation when changing pages
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, anim) {
            final offset = Tween<Offset>(
              begin: Offset(_forward ? 1 : -1, 0), // slide from right or left
              end: Offset.zero,
            ).animate(anim);
            return SlideTransition(position: offset, child: child);
          },
          // Switch between different drawer pages
          child: switch (page) {
            DrawerPage.root => RootMenu(
              key: const ValueKey("root"),
              onOpenSettings: () => _push(DrawerPage.settings),
              onOpenReport: () => _push(DrawerPage.report),
            ),
            DrawerPage.settings => SettingsMenu(
              key: const ValueKey("settings"),
              onBack: _pop,
            ),
            DrawerPage.report => ReportMenu(
              key: const ValueKey("report"),
              onBack: _pop,
            ),
          },
        ),
      ),
    );
  }
}

/// ======================= ROOT MENU =======================
class RootMenu extends StatelessWidget {
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenReport;

  const RootMenu({
    super.key,
    required this.onOpenSettings,
    required this.onOpenReport,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const DrawerHeader(child: Text("AMBEL")),
        _tile(Icons.person, "My Account", () {}),
        _tile(Icons.message, "Message", () {}),
        _tile(Icons.event, "Schedule", () {}),
        _tile(Icons.payment, "Payment", () {}),
        _tile(Icons.bar_chart, "Report", onOpenReport), // open Report submenu
        _tile(Icons.settings, "Settings", onOpenSettings), // open Settings submenu
      ],
    );
  }
}

/// ======================= SETTINGS MENU =======================
class SettingsMenu extends StatelessWidget {
  final VoidCallback onBack;

  const SettingsMenu({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(
          leading: const Icon(Icons.arrow_back),
          title: const Text("Back"),
          onTap: onBack,
        ),
        const Divider(),
        _tile(Icons.info, "Basic Info", () {}),
        _tile(Icons.alarm, "Reminder", () {}),
        _tile(Icons.schedule, "Schedule", () {}),
        _tile(Icons.security, "Security", () {}),
        _tile(Icons.integration_instructions, "Integration", () {}),
      ],
    );
  }
}

/// ======================= REPORT MENU =======================
class ReportMenu extends StatelessWidget {
  final VoidCallback onBack;

  const ReportMenu({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(
          leading: const Icon(Icons.arrow_back),
          title: const Text("Back"),
          onTap: onBack,
        ),
        const Divider(),
        _tile(Icons.analytics, "Sales Report", () {}),
        _tile(Icons.show_chart, "Growth Report", () {}),
        _tile(Icons.pie_chart, "Expense Report", () {}),
      ],
    );
  }
}

/// ======================= Helper for ListTile =======================
ListTile _tile(IconData icon, String title, VoidCallback onTap) {
  return ListTile(
    leading: Icon(icon),
    title: Text(title),
    onTap: onTap,
  );
}
