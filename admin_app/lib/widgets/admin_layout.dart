import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'admin_sidebar.dart';

class AdminLayout extends StatefulWidget {
  final Widget child; // The content of the page
  final String currentRoute; // To highlight the menu item

  const AdminLayout({
    super.key,
    required this.child,
    required this.currentRoute,
  });

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _navigateTo(String route) {
    if (route == widget.currentRoute) return;

    // Close drawer if open (mobile)
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.pop(context);
    }

    // Use pushReplacement to avoid building a huge stack
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    // Check screen width
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: !isDesktop
          ? Drawer(
              child: AdminSidebar(
                currentRoute: widget.currentRoute,
                onNavigate: _navigateTo,
              ),
            )
          : null,
      appBar: !isDesktop
          ? AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.menu_rounded, color: Colors.black),
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              ),
              title: Text(
                _getPageTitle(widget.currentRoute),
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            )
          : null,
      body: Row(
        children: [
          // Desktop Sidebar
          if (isDesktop)
            AdminSidebar(
              currentRoute: widget.currentRoute,
              onNavigate: _navigateTo,
            ),

          // Main Content
          Expanded(child: widget.child),
        ],
      ),
    );
  }

  String _getPageTitle(String route) {
    if (route == '/') return 'Dashboard';
    String title = route.replaceAll('/', '').replaceAll('_', ' ');
    return title
        .split(' ')
        .map(
          (str) => str.isNotEmpty
              ? '${str[0].toUpperCase()}${str.substring(1)}'
              : '',
        )
        .join(' ');
  }
}
