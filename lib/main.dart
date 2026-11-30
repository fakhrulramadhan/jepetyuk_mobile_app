import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/camera/camera_gateway.dart';
import 'features/camera/camera_screen.dart';
import 'features/home/home_screen.dart';
import 'features/templates/template_gallery_screen.dart';

void main() {
  runApp(const JepretYukApp());
}

class JepretYukApp extends StatelessWidget {
  const JepretYukApp({
    super.key,
    this.cameraGateway = const PluginCameraGateway(),
  });

  final CameraGateway cameraGateway;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JepretYuk',
      theme: JepretYukTheme.light,
      home: AppShell(cameraGateway: cameraGateway),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    this.cameraGateway = const PluginCameraGateway(),
  });

  final CameraGateway cameraGateway;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _openCamera() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CameraScreen(cameraGateway: widget.cameraGateway),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onStart: _openCamera,
        onBrowseTemplates: () => setState(() => _selectedIndex = 1),
      ),
      const TemplateGalleryScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: JepretYukColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'Template',
            ),
          ],
        ),
      ),
    );
  }
}
