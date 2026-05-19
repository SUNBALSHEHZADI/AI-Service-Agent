import 'package:flutter/material.dart';
import 'chatbot_tab.dart';
import 'services_tab.dart';
import 'profile_tab.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String userId;
  final String role;

  DashboardScreen({required this.userId, required this.role});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  late List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = [
      ChatbotTab(userId: widget.userId),
      ServicesTab(userId: widget.userId),
      ProfileTab(userId: widget.userId),
    ];
  }

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Slate-900
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.auto_awesome, color: Colors.cyanAccent),
            SizedBox(width: 10),
            Text(
              'Servica',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1E293B), // Slate-800
        elevation: 4,
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white70),
            onPressed: _logout,
          )
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _tabs,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: const Color(0xFF1E293B),
        selectedItemColor: Colors.cyanAccent,
        unselectedItemColor: Colors.white60,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble),
            label: 'AI Chatbot',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view),
            label: 'Services',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_circle),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
