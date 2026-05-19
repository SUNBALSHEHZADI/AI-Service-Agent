import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/service_models.dart';
import '../services/api_service.dart';

class ServicesTab extends StatefulWidget {
  final String userId;

  ServicesTab({required this.userId});

  @override
  _ServicesTabState createState() => _ServicesTabState();
}

class _ServicesTabState extends State<ServicesTab> {
  final ApiService _apiService = ApiService();
  String? _selectedCategory;
  List<Provider> _providers = [];
  bool _isLoading = false;
  
  bool _showMap = false;
  Provider? _selectedMapProvider;

  final List<Map<String, dynamic>> _categories = [
    {
      'name': 'AC Technician',
      'desc': 'AC servicing, gas refilling, filter washing, and cooling repairs.',
      'icon': Icons.ac_unit,
      'color': Colors.blueAccent
    },
    {
      'name': 'Plumber',
      'desc': 'Leak repairs, kitchen/bathroom fittings, and water tank cleaning.',
      'icon': Icons.water_drop,
      'color': Colors.cyan
    },
    {
      'name': 'Electrician',
      'desc': 'Wiring installations, short circuit fixes, fan and bulb setups.',
      'icon': Icons.electric_bolt,
      'color': Colors.amberAccent
    },
    {
      'name': 'Painter',
      'desc': 'Wall painting, wood polishing, and wallpaper installations.',
      'icon': Icons.format_paint,
      'color': Colors.pinkAccent
    },
    {
      'name': 'Cleaning',
      'desc': 'Full home deep sanitization, carpet washing, and sofa cleaning.',
      'icon': Icons.cleaning_services,
      'color': Colors.greenAccent
    },
    {
      'name': 'Carpenter',
      'desc': 'Furniture woodwork repair, door lock fixes, and cabinets.',
      'icon': Icons.handyman,
      'color': Colors.orangeAccent
    },
    {
      'name': 'Appliance Repair',
      'desc': 'Fridge, washing machine, microwave, and dispenser maintenance.',
      'icon': Icons.kitchen,
      'color': Colors.redAccent
    },
    {
      'name': 'Gardener',
      'desc': 'Lawn mowing, plant pruning, weeding, and garden designing.',
      'icon': Icons.grass,
      'color': Colors.lightGreenAccent
    },
    {
      'name': 'Pest Control',
      'desc': 'Fumigation treatment, insect sprays, and termite control.',
      'icon': Icons.bug_report,
      'color': Colors.blueGrey
    },
    {
      'name': 'CCTV Installer',
      'desc': 'Security camera installation, DVR config, and surveillance checks.',
      'icon': Icons.videocam,
      'color': Colors.purpleAccent
    },
  ];

  void _loadProviders(String category) async {
    setState(() {
      _selectedCategory = category;
      _isLoading = true;
      _providers = [];
      _showMap = false;
      _selectedMapProvider = null;
    });

    try {
      final all = await _apiService.getProviders();
      setState(() {
        _providers = all.where((p) => p.serviceType.toLowerCase() == category.toLowerCase()).toList();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading providers: $e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _bookProvider(Provider provider) async {
    setState(() => _isLoading = true);
    try {
      bool success = await _apiService.manualBook(widget.userId, provider.id);
      if (success) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF1E293B),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.greenAccent),
                SizedBox(width: 10),
                Text('Booking Confirmed', style: TextStyle(color: Colors.white)),
              ],
            ),
            content: Text(
              'Your booking with ${provider.name} is successfully confirmed for tomorrow at 10:00 AM.\n\nHourly Rate: ${provider.hourlyRate.toInt()} PKR',
              style: TextStyle(color: Colors.white70, height: 1.4),
            ),
            actions: [
              TextButton(
                child: Text('OK', style: TextStyle(color: Colors.cyanAccent)),
                onPressed: () => Navigator.pop(context),
              )
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking failed'), backgroundColor: Colors.redAccent),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error booking provider: $e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedCategory == null) {
      return _buildCategoriesGrid();
    } else {
      return _buildProvidersList();
    }
  }

  Widget _buildCategoriesGrid() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Explore Home Services',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          SizedBox(height: 10),
          Text(
            'Select a category to view and book professional service providers directly.',
            style: TextStyle(fontSize: 14, color: Colors.white60),
          ),
          SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1,
                mainAxisSpacing: 12,
                childAspectRatio: 4.2,
              ),
              itemCount: _categories.length,
              itemBuilder: (context, idx) {
                final cat = _categories[idx];
                return GestureDetector(
                  onTap: () => _loadProviders(cat['name']),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: cat['color'].withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: cat['color'].withOpacity(0.2),
                          child: Icon(cat['icon'], color: cat['color'], size: 28),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                cat['name'],
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              SizedBox(height: 4),
                              Text(
                                cat['desc'],
                                style: TextStyle(fontSize: 12, color: Colors.white70),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios, color: Colors.white30, size: 16)
                      ],
                    ),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }

  Widget _buildProvidersList() {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: const Color(0xFF1E293B),
          child: Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () {
                  setState(() {
                    _selectedCategory = null;
                    _showMap = false;
                    _selectedMapProvider = null;
                  });
                },
              ),
              SizedBox(width: 10),
              Text(
                '$_selectedCategory Providers',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              Spacer(),
              if (_isLoading)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.cyanAccent),
                )
            ],
          ),
        ),
        
        Container(
          padding: EdgeInsets.symmetric(vertical: 8),
          color: const Color(0xFF0F172A),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => setState(() => _showMap = false),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: !_showMap ? Colors.cyanAccent : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.cyanAccent),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.list, color: !_showMap ? Colors.black : Colors.cyanAccent, size: 18),
                      SizedBox(width: 6),
                      Text(
                        'List View',
                        style: TextStyle(
                          color: !_showMap ? Colors.black : Colors.cyanAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 16),
              GestureDetector(
                onTap: () => setState(() {
                  _showMap = true;
                  if (_providers.isNotEmpty) {
                    _selectedMapProvider = _providers.first;
                  }
                }),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: _showMap ? Colors.cyanAccent : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.cyanAccent),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.map, color: _showMap ? Colors.black : Colors.cyanAccent, size: 18),
                      SizedBox(width: 6),
                      Text(
                        'Map View',
                        style: TextStyle(
                          color: _showMap ? Colors.black : Colors.cyanAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        
        Expanded(
          child: _providers.isEmpty && !_isLoading
              ? Center(
                  child: Text(
                    'No providers registered in this category.',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                )
              : _showMap
                  ? _buildMapScreen()
                  : _buildProvidersListView(),
        )
      ],
    );
  }

  Widget _buildProvidersListView() {
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: _providers.length,
      itemBuilder: (context, index) {
        final provider = _providers[index];
        
        List<Widget> stars = [];
        int fullStars = provider.rating.floor();
        for (int i = 0; i < 5; i++) {
          if (i < fullStars) {
            stars.add(Icon(Icons.star, color: Colors.amberAccent, size: 14));
          } else {
            stars.add(Icon(Icons.star_border, color: Colors.white24, size: 14));
          }
        }

        return Card(
          color: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.indigoAccent.withOpacity(0.2)),
          ),
          elevation: 6,
          margin: EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.cyanAccent.withOpacity(0.2),
                      child: Icon(Icons.person, color: Colors.cyanAccent, size: 28),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            provider.name,
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.location_on, color: Colors.redAccent, size: 14),
                              SizedBox(width: 4),
                              Text(
                                provider.location,
                                style: TextStyle(color: Colors.white60, fontSize: 13),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${provider.hourlyRate.toInt()} PKR/hr',
                          style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        SizedBox(height: 4),
                        Row(children: stars),
                      ],
                    )
                  ],
                ),
                Divider(height: 24, color: Colors.white12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.workspace_premium, color: Colors.amberAccent, size: 14),
                          SizedBox(width: 4),
                          Text(
                            provider.workExperience ?? '5 years experience',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.done_all, color: Colors.greenAccent, size: 14),
                          SizedBox(width: 4),
                          Text(
                            '${provider.successRate ?? "95%"} Job Success',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.phone, color: Colors.greenAccent, size: 14),
                        SizedBox(width: 6),
                        Text(
                          provider.contactNumber ?? 'N/A',
                          style: TextStyle(color: Colors.white60, fontSize: 13),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyanAccent,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      ),
                      child: Text('Book Now', style: TextStyle(fontWeight: FontWeight.bold)),
                      onPressed: () => _bookProvider(provider),
                    )
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMapScreen() {
    LatLng center = LatLng(33.68, 73.04);
    if (_providers.isNotEmpty && _providers.first.latitude != null) {
      center = LatLng(_providers.first.latitude!, _providers.first.longitude!);
    }

    final markers = _providers.map((p) {
      final isSelected = _selectedMapProvider?.id == p.id;
      return Marker(
        point: LatLng(p.latitude ?? 33.68, p.longitude ?? 73.04),
        width: 60,
        height: 60,
        child: GestureDetector(
          onTap: () {
            setState(() {
              _selectedMapProvider = p;
            });
          },
          child: Icon(
            Icons.location_on,
            color: isSelected ? Colors.cyanAccent : Colors.redAccent,
            size: isSelected ? 46 : 36,
          ),
        ),
      );
    }).toList();

    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: center,
            initialZoom: 12.5,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.antigravity.serviceathome',
            ),
            MarkerLayer(markers: markers),
          ],
        ),
        
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A).withOpacity(0.9),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.cyanAccent.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.cyanAccent, size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Select a map pin to view provider details',
                    style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
        
        if (_selectedMapProvider != null)
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: _buildMapOverlayCard(_selectedMapProvider!),
          )
      ],
    );
  }

  Widget _buildMapOverlayCard(Provider provider) {
    return Card(
      color: const Color(0xFF1E293B).withOpacity(0.95),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.cyanAccent.withOpacity(0.4)),
      ),
      elevation: 10,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.cyanAccent.withOpacity(0.2),
                  child: Icon(Icons.person, color: Colors.cyanAccent),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        provider.name,
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '${provider.location} • ${provider.workExperience ?? "5 years experience"}',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: Colors.white30, size: 18),
                  onPressed: () => setState(() => _selectedMapProvider = null),
                )
              ],
            ),
            Divider(height: 16, color: Colors.white12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${provider.hourlyRate.toInt()} PKR/hr',
                      style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    Text(
                      'Rating: ${provider.rating} ★ • Job Success: ${provider.successRate ?? "95%"}',
                      style: TextStyle(color: Colors.amberAccent, fontSize: 11),
                    )
                  ],
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyanAccent,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: Text('Book Now', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  onPressed: () => _bookProvider(provider),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
