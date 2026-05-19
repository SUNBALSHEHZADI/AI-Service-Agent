import 'package:flutter/material.dart';

class ProfileTab extends StatefulWidget {
  final String userId;

  ProfileTab({required this.userId});

  @override
  _ProfileTabState createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final _formKey = GlobalKey<FormState>();
  
  // Profile form state variables
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _contactController;
  late TextEditingController _ageController;
  late TextEditingController _educationController;
  
  String _selectedLocation = 'G-13';
  final List<String> _locations = ['G-13', 'G-11', 'F-10', 'F-11', 'Gulberg', 'DHA', 'Saddar'];
  
  // Preferred services selection
  final Map<String, bool> _prefServices = {
    'AC Repair': true,
    'Plumbing': false,
    'Electrical Work': true,
    'Painting': false,
    'House Cleaning': false,
  };

  @override
  void initState() {
    super.initState();
    // Default initial mock profile details
    _nameController = TextEditingController(text: 'Kamran Khan');
    _emailController = TextEditingController(text: 'kamran@example.com');
    _contactController = TextEditingController(text: '+92 300 1234567');
    _ageController = TextEditingController(text: '28');
    _educationController = TextEditingController(text: 'Bachelor in CS');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _contactController.dispose();
    _ageController.dispose();
    _educationController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      // Simulate profile sync to DB
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.cloud_done, color: Colors.greenAccent),
              SizedBox(width: 10),
              Text('Profile saved and synced successfully!'),
            ],
          ),
          backgroundColor: const Color(0xFF1E293B),
        ),
      );
    }
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {TextInputType inputType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        keyboardType: inputType,
        style: TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.white60),
          prefixIcon: Icon(icon, color: Colors.cyanAccent),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white24),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.cyanAccent),
          ),
          filled: true,
          fillColor: const Color(0xFF1E293B),
        ),
        validator: (v) => v!.isEmpty ? 'Required field' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile Image Header
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 55,
                    backgroundColor: Colors.cyanAccent.withOpacity(0.2),
                    child: Icon(Icons.person, size: 70, color: Colors.cyanAccent),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.cyanAccent,
                      child: Icon(Icons.camera_alt, size: 16, color: Colors.black),
                    ),
                  )
                ],
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Complete Your Profile',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.white60),
            ),
            SizedBox(height: 30),
            
            _buildTextField(_nameController, 'Full Name', Icons.badge),
            _buildTextField(_emailController, 'Email Address', Icons.email, inputType: TextInputType.emailAddress),
            _buildTextField(_contactController, 'Contact Number', Icons.phone, inputType: TextInputType.phone),
            
            Row(
              children: [
                Expanded(
                  child: _buildTextField(_ageController, 'Age', Icons.cake, inputType: TextInputType.number),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(_educationController, 'Education', Icons.school),
                ),
              ],
            ),
            
            // Location Selection
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: DropdownButtonFormField<String>(
                value: _selectedLocation,
                dropdownColor: const Color(0xFF1E293B),
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Primary Location Sector',
                  labelStyle: TextStyle(color: Colors.white60),
                  prefixIcon: Icon(Icons.location_on, color: Colors.cyanAccent),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.white24),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.cyanAccent),
                  ),
                  filled: true,
                  fillColor: const Color(0xFF1E293B),
                ),
                items: _locations.map((loc) => DropdownMenuItem(value: loc, child: Text(loc))).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedLocation = val!;
                  });
                },
              ),
            ),
            
            SizedBox(height: 10),
            Text(
              'Preferred Service Categories',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            SizedBox(height: 10),
            
            // Service category choices
            Column(
              children: _prefServices.keys.map((key) {
                return CheckboxListTile(
                  title: Text(key, style: TextStyle(color: Colors.white)),
                  activeColor: Colors.cyanAccent,
                  checkColor: Colors.black,
                  value: _prefServices[key],
                  onChanged: (val) {
                    setState(() {
                      _prefServices[key] = val!;
                    });
                  },
                );
              }).toList(),
            ),
            
            SizedBox(height: 24),
            
            ElevatedButton(
              onPressed: _saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyanAccent,
                foregroundColor: Colors.black,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'SAVE PROFILE',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.1),
              ),
            ),
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
