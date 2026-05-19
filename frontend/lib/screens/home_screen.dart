import 'dart:async';
import 'package:flutter/material.dart';
import '../models/service_models.dart';
import '../services/api_service.dart';
import 'portal_selection_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final ApiService _apiService = ApiService();
  
  bool _isLoading = false;
  OrchestrationResponse? _response;
  
  late AnimationController _rotationController;
  
  // Custom states for the animated typewriter console trace
  List<ReasoningLog> _visibleLogs = [];
  int _currentLogIndex = 0;
  Timer? _logTimer;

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
    _logTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _submitRequest() async {
    if (_controller.text.isEmpty) return;
    FocusScope.of(context).unfocus();
    
    setState(() {
      _isLoading = true;
      _response = null;
      _visibleLogs = [];
      _currentLogIndex = 0;
    });
    
    _logTimer?.cancel();
    _rotationController.repeat();

    try {
      final response = await _apiService.orchestrateService(_controller.text, 'en');
      
      setState(() {
        _response = response;
      });
      
      // Simulate sequential 10-agent execution delay for visual WOW factor
      _animateAgentSwarm(response.logs);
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

  void _animateAgentSwarm(List<ReasoningLog> allLogs) {
    if (allLogs.isEmpty) {
      setState(() {
        _isLoading = false;
      });
      _rotationController.stop();
      return;
    }
    
    const interval = Duration(milliseconds: 900);
    _logTimer = Timer.periodic(interval, (timer) {
      if (_currentLogIndex < allLogs.length) {
        setState(() {
          _visibleLogs.add(allLogs[_currentLogIndex]);
          _currentLogIndex++;
        });
      } else {
        timer.cancel();
        _rotationController.stop();
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => PortalSelectionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Slate-900 (Ultra-Premium Dark theme)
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
      body: Column(
        children: [
          Expanded(
            child: _response == null && !_isLoading
                ? _buildEmptyState()
                : _buildTraceConsole(),
          ),
          _buildChatInput(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Antigravity Emblem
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
              'Autonomous Service Orchestrator',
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
        // Antigravity Engine Live status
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
                      _isLoading ? 'Reasoning execution logs in terminal...' : 'All 10 orchestration steps verified.',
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
        SizedBox(height: 24),
        
        _buildSectionHeader('Live Agent Swarm Console (${_visibleLogs.length}/10)', Icons.terminal, Colors.cyanAccent),
        
        // Show visible logs sequentially
        ..._visibleLogs.map((log) => _buildTypewriterAgentCard(log)).toList(),
        
        if (!_isLoading && _response != null) ...[
          SizedBox(height: 24),
          _buildSectionHeader('Selected Home Service Provider', Icons.engineering, Colors.amberAccent),
          if (_response!.selectedProvider != null)
            _buildPremiumProviderCard(_response!.selectedProvider!),
            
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

  Widget _buildTypewriterAgentCard(ReasoningLog log) {
    // Determine icon based on agent name
    IconData agentIcon = Icons.smart_toy;
    if (log.agent.contains("Language")) agentIcon = Icons.translate;
    if (log.agent.contains("Intent")) agentIcon = Icons.saved_search;
    if (log.agent.contains("Location")) agentIcon = Icons.map;
    if (log.agent.contains("Discovery")) agentIcon = Icons.travel_explore;
    if (log.agent.contains("Profiling")) agentIcon = Icons.assignment_ind;
    if (log.agent.contains("Routing")) agentIcon = Icons.directions_run;
    if (log.agent.contains("Negotiator")) agentIcon = Icons.monetization_on;
    if (log.agent.contains("Ranking")) agentIcon = Icons.star;
    if (log.agent.contains("Booking")) agentIcon = Icons.check_circle_outline;

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.indigoAccent.withOpacity(0.2)),
      ),
      child: ListTile(
        leading: Icon(agentIcon, color: Colors.cyanAccent),
        title: Text(
          log.agent,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            log.thought,
            style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.3),
          ),
        ),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.indigo.shade900,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            log.action,
            style: TextStyle(color: Colors.cyanAccent, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumProviderCard(Provider provider) {
    // Show rating stars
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
          // Scheduled Reminder Note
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
}
