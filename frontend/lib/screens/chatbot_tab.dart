import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/service_models.dart';
import '../services/api_service.dart';

class ChatbotTab extends StatefulWidget {
  final String userId;

  ChatbotTab({required this.userId});

  @override
  _ChatbotTabState createState() => _ChatbotTabState();
}

class _ChatbotTabState extends State<ChatbotTab> with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final ApiService _apiService = ApiService();
  
  bool _isLoading = false;
  OrchestrationResponse? _response;
  
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _submitRequest() async {
    if (_controller.text.isEmpty) return;
    FocusScope.of(context).unfocus();
    
    setState(() {
      _isLoading = true;
      _response = null;
    });
    
    _rotationController.repeat();

    try {
      final response = await _apiService.orchestrateService(_controller.text, 'en');
      
      setState(() {
        _response = response;
        _isLoading = false;
      });
      _rotationController.stop();
    } catch (e) {
      _rotationController.stop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: _response == null && !_isLoading
              ? _buildEmptyState()
              : _buildTraceConsole(),
        ),
        _buildChatInput(),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.indigoAccent.withOpacity(0.3), Colors.transparent],
                ),
              ),
              child: Icon(Icons.blur_circular, size: 90, color: Colors.indigoAccent),
            ),
            SizedBox(height: 20),
            Text(
              'Autonomous Swarm Chat',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            SizedBox(height: 10),
            Text(
              'Powered by Google Antigravity & Groq Llama-3',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.indigo.shade200, letterSpacing: 1),
            ),
            SizedBox(height: 30),
            _buildSamplePromptCard("Mujhe kal subah G-13 mein AC technician chahiye, budget 1500 rupees"),
            SizedBox(height: 10),
            _buildSamplePromptCard("I need an electrician in G-11 near me, budget 2000"),
          ],
        ),
      ),
    );
  }

  Widget _buildSamplePromptCard(String text) {
    return GestureDetector(
      onTap: () {
        _controller.text = text;
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.indigoAccent.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(Icons.chat_bubble_outline, color: Colors.amberAccent, size: 18),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: Colors.white70, fontSize: 14, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTraceConsole() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.indigoAccent.withOpacity(0.4)),
          ),
          child: Row(
            children: [
              RotationTransition(
                turns: _rotationController,
                child: Icon(Icons.blur_circular, color: Colors.cyanAccent, size: 50),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isLoading ? 'ANTIGRAVITY: Active Swarm Running' : 'ANTIGRAVITY: Decision Completed',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    SizedBox(height: 4),
                    Text(
                      _isLoading ? 'Orchestrating agents in background...' : 'Orchestration completed successfully.',
                      style: TextStyle(color: Colors.cyanAccent, fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (_isLoading)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.cyanAccent),
                ),
            ],
          ),
        ),
        
        if (!_isLoading && _response != null) ...[
          SizedBox(height: 24),
          _buildSectionHeader('Selected Home Service Provider', Icons.engineering, Colors.amberAccent),
          if (_response!.selectedProvider != null) ...[
            _buildPremiumProviderCard(_response!.selectedProvider!),
            SizedBox(height: 24),
            _buildSectionHeader('Provider Location Routing Map', Icons.map, Colors.cyanAccent),
            _buildMiniMap(_response!.selectedProvider!),
          ],
            
          SizedBox(height: 24),
          _buildSectionHeader('Booking Confirmation', Icons.offline_pin, Colors.greenAccent),
          _buildFinalResponseCard(_response!.finalResponse),
        ]
      ],
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, top: 8.0),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          SizedBox(width: 10),
          Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color, letterSpacing: 1),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumProviderCard(Provider provider) {
    List<Widget> stars = [];
    int fullStars = provider.rating.floor();
    for (int i = 0; i < 5; i++) {
      if (i < fullStars) {
        stars.add(Icon(Icons.star, color: Colors.amberAccent, size: 16));
      } else {
        stars.add(Icon(Icons.star_border, color: Colors.white24, size: 16));
      }
    }

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.amberAccent.withOpacity(0.3)),
      ),
      color: const Color(0xFF1E293B),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.amberAccent.withOpacity(0.2),
                  child: Icon(Icons.person, color: Colors.amberAccent, size: 36),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        provider.name,
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '${provider.serviceType} • ${provider.location}',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.amberAccent.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${provider.hourlyRate.toInt()} PKR/hr',
                    style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                )
              ],
            ),
            Divider(height: 24, color: Colors.white24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: stars,
                ),
                Text(
                  '${provider.distanceKm ?? 2.1} km away',
                  style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
            if (provider.contactNumber != null) ...[
              SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.phone, color: Colors.green, size: 18),
                  SizedBox(width: 8),
                  Text(provider.contactNumber!, style: TextStyle(color: Colors.white70, fontSize: 14)),
                  Spacer(),
                  Icon(Icons.calendar_today, color: Colors.blueAccent, size: 18),
                  SizedBox(width: 8),
                  Text(provider.availabilityHours ?? '09:00 AM - 05:00 PM', style: TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildFinalResponseCard(String response) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.shade900.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.mark_email_read, color: Colors.greenAccent, size: 30),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Booking Registered Successfully!',
                  style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            response,
            style: TextStyle(fontSize: 15, color: Colors.white70, height: 1.4),
          ),
          SizedBox(height: 12),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.green.shade900.withOpacity(0.4),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.alarm, color: Colors.greenAccent, size: 16),
                SizedBox(width: 8),
                Text(
                  'Follow-up: Reminder scheduled 1 hour before appointment',
                  style: TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildChatInput() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, -2))],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Enter booking request (e.g. AC Repair in G-13)...',
                  hintStyle: TextStyle(color: Colors.white30),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: const Color(0xFF0F172A),
                  contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                ),
                onSubmitted: (_) => _submitRequest(),
              ),
            ),
            SizedBox(width: 12),
            CircleAvatar(
              radius: 25,
              backgroundColor: Colors.indigoAccent,
              child: IconButton(
                icon: Icon(Icons.send, color: Colors.white),
                onPressed: _submitRequest,
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildMiniMap(Provider provider) {
    final providerLatLng = LatLng(provider.latitude ?? 33.68, provider.longitude ?? 73.04);
    final userLatLng = LatLng(33.68, 73.04);

    return Container(
      height: 220,
      margin: EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.cyanAccent.withOpacity(0.3)),
      ),
      clipBehavior: Clip.antiAlias,
      child: FlutterMap(
        options: MapOptions(
          initialCenter: providerLatLng,
          initialZoom: 13.0,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.antigravity.serviceathome',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: providerLatLng,
                width: 75,
                height: 75,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        provider.name,
                        style: TextStyle(color: Colors.cyanAccent, fontSize: 7, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(Icons.location_on, color: Colors.cyanAccent, size: 28),
                  ],
                ),
              ),
              Marker(
                point: userLatLng,
                width: 75,
                height: 75,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'You',
                        style: TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Icon(Icons.person_pin_circle, color: Colors.redAccent, size: 28),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
