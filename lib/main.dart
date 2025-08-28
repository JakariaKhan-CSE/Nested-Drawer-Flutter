import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const HomePage(),
      theme: ThemeData(useMaterial3: true),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nested Drawer Demo')),
      drawer: const _SideDrawer(),
      body: const Center(child: Text('Your page content')),
    );
  }
}

enum _DrawerPage { root, settings }

class _SideDrawer extends StatefulWidget {
  const _SideDrawer({super.key});

  @override
  State<_SideDrawer> createState() => _SideDrawerState();
}

class _SideDrawerState extends State<_SideDrawer> {
  final _stack = <_DrawerPage>[_DrawerPage.root];
  bool _forward = true;

  void _push(_DrawerPage page) {
    setState(() {
      _forward = true;
      _stack.add(page);
    });
  }

  bool _pop() {
    if (_stack.length > 1) {
      setState(() {
        _forward = false;
        _stack.removeLast();
      });
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final page = _stack.last;
    final width = page == _DrawerPage.root ? 300.0 : 240.0;

    return Drawer(
      width: width,
      child: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (child, anim) {
            final tween = Tween<Offset>(
              begin: Offset(_forward ? 1 : -1, 0),
              end: Offset.zero,
            ).chain(CurveTween(curve: Curves.easeOutCubic));
            return SlideTransition(position: anim.drive(tween), child: child);
          },
          child: switch (page) {
            _DrawerPage.root => _RootMenu(
              key: const ValueKey('root'),
              onOpenSettings: () => _push(_DrawerPage.settings),
            ),
            _ => _SettingsMenu(
              key: const ValueKey('settings'),
              onBack: _pop,
              onOpenSecurity: () {
                // Do something, then close the drawer:
                Navigator.of(context).pop(); // closes the drawer
              },
            ),
          },
        ),
      ),
    );
  }
}

class _RootMenu extends StatelessWidget {
  final VoidCallback onOpenSettings;
  const _RootMenu({super.key, required this.onOpenSettings});

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const PageStorageKey('rootMenu'),
      children: [
        const _Header(title: 'AMBEL'),
        _tile(Icons.person, 'My Account', () {}),
        _tile(Icons.message_outlined, 'Message', () {}),
        _tile(Icons.event, 'Schedule', () {}),
        _tile(Icons.credit_card, 'Payment', () {}),
        _tile(Icons.insert_chart_outlined, 'Report', () {}),
        _tile(Icons.settings_outlined, 'Settings', onOpenSettings),
      ],
    );
  }
}

class _SettingsMenu extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onOpenSecurity;
  const _SettingsMenu({
    super.key,
    required this.onBack,
    required this.onOpenSecurity,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const PageStorageKey('settingsMenu'),
      children: [
        ListTile(
          leading: const Icon(Icons.arrow_back),
          title: const Text('Back'),
          onTap: onBack,
        ),
        const Divider(height: 0),
        _tile(Icons.info_outline, 'Basic Info', () {}),
        _tile(Icons.alarm, 'Reminder', () {}),
        _tile(Icons.event, 'Schedule', () {}),
        _tile(Icons.lock_outline, 'Security', onOpenSecurity),
        _tile(Icons.integration_instructions, 'Integration', () {}),
      ],
    );
  }
}

/* === helpers === */

class _Header extends StatelessWidget {
  final String title;
  const _Header({required this.title});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      trailing: IconButton(
        icon: const Icon(Icons.close),
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }
}

ListTile _tile(IconData icon, String title, VoidCallback onTap) {
  return ListTile(
    leading: Icon(icon),
    title: Text(title),
    onTap: onTap, // NOTE: do NOT pop the drawer here if you want to stay inside it
  );
}
