import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _contactController = TextEditingController();
  final _passwordController = TextEditingController();
  
  final ApiService _apiService = ApiService();
  bool _isLoading = false;
  bool _isSignUpMode = false; // Toggle between Login and Signup

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    try {
      if (_isSignUpMode) {
        // Register User
        final userData = {
          'name': _nameController.text,
          'address': 'G-13', // Default mock location
          'email': _emailController.text,
          'contact_number': _contactController.text,
          'password': _passwordController.text,
        };
        
        bool success = await _apiService.registerUser(userData);
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Registration successful! Logging in...')),
          );
          _login();
        } else {
          throw Exception('Registration failed');
        }
      } else {
        // Login
        _login();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: $e'),
        backgroundColor: Colors.redAccent,
      ));
      setState(() => _isLoading = false);
    }
  }

  void _login() async {
    try {
      final response = await _apiService.login(
        'user',
        _emailController.text,
        _passwordController.text,
      );
      
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response['message'])));
      
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => DashboardScreen(
            userId: response['user_id'] ?? 'usr_123',
            role: 'user',
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Login failed: $e'),
        backgroundColor: Colors.redAccent,
      ));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _mockGoogleLogin() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Logging in with Google Account (Mocked)...')),
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => DashboardScreen(
          userId: 'usr_google_777',
          role: 'user',
        ),
      ),
    );
  }

  void _fastLaneBypass() async {
    setState(() => _isLoading = true);
    try {
      final randomId = DateTime.now().millisecondsSinceEpoch % 10000;
      final email = 'user_$randomId@example.com';
      final password = 'password$randomId';
      
      final userData = {
        'name': 'Demo User $randomId',
        'address': 'G-13',
        'email': email,
        'contact_number': '03001234567',
        'password': password,
      };
      
      bool success = await _apiService.registerUser(userData);
      if (success) {
        _emailController.text = email;
        _passwordController.text = password;
        _login();
      } else {
        throw Exception('Bypass registration failed');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Bypass Onboard Failed: $e'),
        backgroundColor: Colors.redAccent,
      ));
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [const Color(0xFF0F172A), const Color(0xFF1E293B)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.auto_awesome, size: 80, color: Colors.cyanAccent),
                  SizedBox(height: 16),
                  Text(
                    'Servica',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.5),
                  ),
                  SizedBox(height: 8),
                  Text(
                    _isSignUpMode ? 'Create a new account' : 'Log in to your account',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.white60),
                  ),
                  SizedBox(height: 36),
                  
                  if (_isSignUpMode) ...[
                    TextFormField(
                      controller: _nameController,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Full Name',
                        labelStyle: TextStyle(color: Colors.white60),
                        prefixIcon: Icon(Icons.person, color: Colors.cyanAccent),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white24)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.cyanAccent)),
                        filled: true,
                        fillColor: const Color(0xFF1E293B),
                      ),
                      validator: (v) => v!.isEmpty ? 'Please enter your name' : null,
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _contactController,
                      keyboardType: TextInputType.phone,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Contact Number',
                        labelStyle: TextStyle(color: Colors.white60),
                        prefixIcon: Icon(Icons.phone, color: Colors.cyanAccent),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white24)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.cyanAccent)),
                        filled: true,
                        fillColor: const Color(0xFF1E293B),
                      ),
                      validator: (v) => v!.isEmpty ? 'Please enter your contact number' : null,
                    ),
                    SizedBox(height: 16),
                  ],
                  
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Email Address',
                      labelStyle: TextStyle(color: Colors.white60),
                      prefixIcon: Icon(Icons.email, color: Colors.cyanAccent),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white24)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.cyanAccent)),
                      filled: true,
                      fillColor: const Color(0xFF1E293B),
                    ),
                    validator: (v) => v!.isEmpty ? 'Please enter your email' : null,
                  ),
                  SizedBox(height: 16),
                  
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    style: TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      labelStyle: TextStyle(color: Colors.white60),
                      prefixIcon: Icon(Icons.lock, color: Colors.cyanAccent),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white24)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.cyanAccent)),
                      filled: true,
                      fillColor: const Color(0xFF1E293B),
                    ),
                    validator: (v) => v!.length < 6 ? 'Password must be at least 6 characters' : null,
                  ),
                  SizedBox(height: 30),
                  
                  _isLoading
                      ? Center(child: CircularProgressIndicator(color: Colors.cyanAccent))
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ElevatedButton(
                              onPressed: _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.cyanAccent,
                                foregroundColor: Colors.black,
                                padding: EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: Text(
                                _isSignUpMode ? 'SIGN UP' : 'LOG IN',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                              ),
                            ),
                            SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: _mockGoogleLogin,
                              icon: Icon(Icons.g_mobiledata, size: 30, color: Colors.redAccent),
                              label: Text('Sign in with Google', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                side: BorderSide(color: Colors.white30),
                              ),
                            ),
                          ],
                        ),
                  SizedBox(height: 24),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isSignUpMode ? 'Already have an account? ' : "Don't have an account? ",
                        style: TextStyle(color: Colors.white70),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _isSignUpMode = !_isSignUpMode;
                          });
                        },
                        child: Text(
                          _isSignUpMode ? 'Log In' : 'Sign Up',
                          style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  
                  Center(
                    child: TextButton.icon(
                      onPressed: _fastLaneBypass,
                      icon: Icon(Icons.auto_awesome, color: Colors.amberAccent, size: 18),
                      label: Text(
                        'Demo Fast Lane (Auto-Onboard)',
                        style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
