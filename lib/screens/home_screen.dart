import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'vehicle_tracking.dart';
import 'driver_management.dart';
import 'fleet_overview.dart';
import 'maintenance.dart';
import 'trip_history.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late GoogleMapController mapController;
  LatLng _currentPosition = const LatLng(12.9791, 80.2180); // Velachery

  // Trip Coordinates
  LatLng _pickupLatLng = const LatLng(13.0827, 80.2707); // Chennai
  LatLng _dropLatLng = const LatLng(12.9716, 77.5946);   // Bangalore

  // Trip state management
  bool _hasAssignedTrip = true;
  String _tripStage = "Assigned"; // Assigned -> En Route to Pickup -> At Pickup -> En Route to Drop -> Completed

  Set<Polyline> _polylines = {};
  Set<Marker> _markers = {};
  final DatabaseReference _rootRef = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: 'https://fleetio-69fb3-default-rtdb.asia-southeast1.firebasedatabase.app/',
  ).ref();


  Map<String, String> _tripDetails = {
    "pickup": "Warehouse, Chennai",
    "drop": "Supermarket, Bangalore",
    "fare": "₹12,500",
    "goodsType": "Perishable Items",
    "description": "Fresh vegetables & dairy products",
    "eta": "5 hours 30 mins",
    "status": "Assigned",
  };

  int _selectedIndex = 0;
  final List<Widget> _pages = [
    const DriverDashboardPage(),
    const EarningsPayoutPage(),
    DriverDashboardScreen(),
    const MaintenancePage(),
    const TripHistoryScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _fetchTripdetails();
    _getCurrentLocation();
    _updateMarkers();
  }
  Future<void> _fetchTripdetails() async {
    final dataSnapshot = await _rootRef.child('vehicles/V9/assignedTrip').get();
    final data = dataSnapshot.value;

    if (data != null && data is Map) {
      setState(() {
        _tripDetails = {
          "pickup": data['from'] ?? 'Anna Nagar Tower',
          "drop": data['to'] ?? 'Chennai Central',
          "fare": data['fare'] != null ? "₹${data['fare']}" : "N/A",
          "goodsType": data['goods_type'] ?? 'General Goods',
          "description": data['description'] ?? 'No description',
          "eta": data['eta'] ?? 'N/A',
          "status": "Assigned",
        };

        // You can optionally set LatLngs if stored in DB too
        _pickupLatLng = LatLng(
          data['pick_up']?[0] ?? _pickupLatLng.latitude,
          data['pick_up']?[1] ?? _pickupLatLng.longitude,
        );
        _dropLatLng = LatLng(
          data['drop']?[0] ?? _dropLatLng.latitude,
          data['drop']?[1]?? _dropLatLng.longitude,
        );
        print(_pickupLatLng);
        print(_dropLatLng);


        _hasAssignedTrip = true;
        _tripStage = "Assigned";
        _updateMarkers();
      });
    } else {
      print("No trip assigned to V9.");
    }
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Location services are disabled."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Check for location permissions
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Location permissions are denied."),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Location permissions are permanently denied."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Get the current position
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    setState(() {
      _currentPosition = const LatLng(12.9791, 80.2180);

    });

    // Animate the camera to the new location
    WidgetsBinding.instance.addPostFrameCallback((_) {
      mapController.animateCamera(
          CameraUpdate.newLatLngZoom(_currentPosition, 15));
    });

    _updateMarkers();
  }

  Future<BitmapDescriptor> _getMarkerIcon(String path) async {
    return await BitmapDescriptor.fromAssetImage(
      ImageConfiguration(size: Size(48, 48)), // Adjust size of the icon as needed
      path,
    );
  }
  Future<void> _updateMarkers() async {
    BitmapDescriptor customIcon = await _getMarkerIcon('assets/car_marker.jpeg');
    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId("current"),
          position: _currentPosition,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: "Your Location"),
        ),
      };

      // Add pickup marker if we haven't picked up yet
      if (_tripStage == "Assigned" || _tripStage == "En Route to Pickup" || _tripStage == "At Pickup") {
        _markers.add(
          Marker(
            markerId: const MarkerId("pickup"),
            position: _pickupLatLng,
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
            infoWindow: InfoWindow(title: "Pickup: ${_tripDetails["pickup"]}"),
          ),
        );
      }

      // Always show drop marker after assignment
      if (_hasAssignedTrip) {
        _markers.add(
          Marker(
            markerId: const MarkerId("drop"),
            position: _dropLatLng,
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
            infoWindow: InfoWindow(title: "Drop: ${_tripDetails["drop"]}"),
          ),
        );
      }
    });
  }

  bool _isNear(LatLng a, LatLng b, {double thresholdInMeters = 500}) {
    double distance = Geolocator.distanceBetween(a.latitude, a.longitude, b.latitude, b.longitude);
    return distance <= thresholdInMeters;
  }

  Future<void> _drawRoute(LatLng start, LatLng end) async {
    const apiKey = "AIzaSyDs2tkczGwioug1GhOZr_OIEOfRNyywjpI";
    final url =
        "https://maps.googleapis.com/maps/api/directions/json?origin=${start.latitude},${start.longitude}&destination=${end.latitude},${end.longitude}&key=$apiKey";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['routes'].isEmpty) {
        print("❌ No route found.");
        return;
      }

      final points = data['routes'][0]['overview_polyline']['points'];
      if (points == null || points.isEmpty) {
        print("❌ Polyline points missing.");
        return;
      }

      final polylinePoints = PolylinePoints().decodePolyline(points);
      final polylineCoordinates = polylinePoints
          .map((point) => LatLng(point.latitude, point.longitude))
          .toList();

      setState(() {
        _polylines.clear();
        _polylines.add(
          Polyline(
            polylineId: const PolylineId('route'),
            color: Colors.blue,
            width: 5,
            points: polylineCoordinates,
          ),
        );
      });

      final bounds = LatLngBounds(
        southwest: LatLng(
          start.latitude < end.latitude ? start.latitude : end.latitude,
          start.longitude < end.longitude ? start.longitude : end.longitude,
        ),
        northeast: LatLng(
          start.latitude > end.latitude ? start.latitude : end.latitude,
          start.longitude > end.longitude ? start.longitude : end.longitude,
        ),
      );

      mapController.animateCamera(CameraUpdate.newLatLngBounds(bounds, 100));
    } else {
      print("❌ Failed to load directions: ${response.body}");
    }
  }

  // Check if vehicle has reached pickup or drop location
  void _checkLocationProgress() {
    // Simulate the vehicle reaching the pickup location
    if (_tripStage == "En Route to Pickup" && _isNear(_currentPosition, _pickupLatLng)) {
      setState(() {
        _tripStage = "At Pickup";
        _tripDetails["status"] = "At Pickup Location";
      });

      // Update UI and show a notification
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("You have reached the pickup location!"),
          backgroundColor: Colors.green,
        ),
      );
    }

    // Simulate the vehicle reaching the drop location
    else if (_tripStage == "En Route to Drop" && _isNear(_currentPosition, _dropLatLng)) {
      setState(() {
        _tripStage = "Completed";
        _tripDetails["status"] = "Completed";
      });

      // Update UI and show a notification
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Trip completed successfully!"),
          backgroundColor: Colors.green,
        ),
      );

      // Save to trip history
      _saveToTripHistory();
    }
  }

  void _saveToTripHistory() {
    // This would connect to your backend or local storage
    // For now, we'll just simulate that it's saved

    // Clear the current trip after a delay
    Future.delayed(const Duration(seconds: 3), () {
      setState(() {
        _hasAssignedTrip = false;
        _polylines.clear();
        _updateMarkers();
      });
    });
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  void _handleTripAction() {
    switch (_tripStage) {
      case "Assigned":
      // Start the trip - head to pickup
        setState(() {
          _tripStage = "En Route to Pickup";
          _tripDetails["status"] = "En Route to Pickup";
        });
        _drawRoute(_currentPosition, _pickupLatLng);
        break;

      case "En Route to Pickup":
      // Already en route to pickup - nothing to do
        break;

      case "At Pickup":
      // At pickup - now head to drop
        setState(() {
          _tripStage = "En Route to Drop";
          _tripDetails["status"] = "En Route to Drop";
        });
        _drawRoute(_currentPosition, _dropLatLng);
        break;

      case "En Route to Drop":
      // Already en route to drop - nothing to do
        break;

      case "Completed":
      // Trip already completed
        _saveToTripHistory();
        break;
    }

    _checkLocationProgress();
    _updateMarkers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Driver Home", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.lightBlue.shade700,
        elevation: 0,
      ),
      body: Column(
        children: [
          _hasAssignedTrip ? _buildTripCard() : _buildNoTripCard(),
          Expanded(
            child: GoogleMap(
              onMapCreated: _onMapCreated,
              initialCameraPosition: CameraPosition(target: _currentPosition, zoom: 12),
              markers: _markers,
              polylines: _polylines,
              myLocationEnabled: true,
              mapType: MapType.normal,
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blue[700],
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        elevation: 10,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => _pages[index]),
            );
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: "Dashboard"),
          BottomNavigationBarItem(icon: Icon(Icons.location_on), label: "Tracking"),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: "Drivers"),
          BottomNavigationBarItem(icon: Icon(Icons.build), label: "Maintenance"),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: "Trips"),
        ],
      ),
    );
  }

  Widget _buildNoTripCard() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        color: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: const Padding(
          padding: EdgeInsets.all(20.0),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.local_shipping_outlined, size: 48, color: Colors.grey),
                SizedBox(height: 10),
                Text(
                  "No Active Trip",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(
                  "Your next delivery will appear here",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTripCard() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        color: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                          Icons.local_shipping,
                          color: Colors.blue[700],
                          size: 24
                      ),
                      const SizedBox(width: 8),
                      Text(
                          "Assigned Trip",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[700]
                          )
                      ),
                    ],
                  ),
                  _buildStatusChip(_tripDetails["status"] ?? "Pending"),
                ],
              ),
              const Divider(thickness: 1),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        _buildLocationItem(
                            icon: Icons.my_location,
                            title: "Pickup",
                            address: _tripDetails["pickup"]!,
                            color: Colors.green
                        ),
                        Container(
                          height: 20,
                          width: 1,
                          margin: const EdgeInsets.only(left: 11.5),
                          color: Colors.grey[300],
                        ),
                        _buildLocationItem(
                            icon: Icons.location_on,
                            title: "Drop",
                            address: _tripDetails["drop"]!,
                            color: Colors.red
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(12)
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.attach_money, size: 16, color: Colors.green),
                            const SizedBox(width: 4),
                            Text(
                              _tripDetails["fare"]!,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.access_time, size: 16, color: Colors.blue),
                            const SizedBox(width: 4),
                            Text(
                              _tripDetails["eta"]!,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8)
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.inventory_2, size: 16, color: Colors.orange),
                        const SizedBox(width: 8),
                        Text(
                          "Goods: ${_tripDetails["goodsType"]!}",
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _tripDetails["description"]!,
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: _buildActionButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationItem({
    required IconData icon,
    required String title,
    required String address,
    required Color color
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              Text(
                address,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(String status) {
    Color chipColor;
    Color textColor = Colors.white;

    switch (status) {
      case "Assigned":
        chipColor = Colors.orange;
        break;
      case "En Route to Pickup":
        chipColor = Colors.blue;
        break;
      case "At Pickup Location":
        chipColor = Colors.green;
        break;
      case "En Route to Drop":
        chipColor = Colors.indigo;
        break;
      case "Completed":
        chipColor = Colors.green.shade700;
        break;
      default:
        chipColor = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: chipColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildActionButton() {
    String buttonText;
    Color buttonColor;
    IconData buttonIcon;

    switch (_tripStage) {
      case "Assigned":
        buttonText = "Start Trip";
        buttonColor = Colors.green;
        buttonIcon = Icons.play_arrow;
        break;
      case "En Route to Pickup":
        buttonText = "Navigate to Pickup";
        buttonColor = Colors.blue;
        buttonIcon = Icons.navigation;
        break;
      case "At Pickup":
        buttonText = "Proceed to Drop";
        buttonColor = Colors.orange;
        buttonIcon = Icons.local_shipping;
        break;
      case "En Route to Drop":
        buttonText = "Navigate to Drop";
        buttonColor = Colors.indigo;
        buttonIcon = Icons.navigation;
        break;
      case "Completed":
        buttonText = "Trip Completed";
        buttonColor = Colors.green.shade700;
        buttonIcon = Icons.check_circle;
        break;
      default:
        buttonText = "Trip Action";
        buttonColor = Colors.grey;
        buttonIcon = Icons.help;
    }

    return ElevatedButton.icon(
      onPressed: _tripStage == "Completed" ? null : _handleTripAction,
      style: ElevatedButton.styleFrom(
        backgroundColor: buttonColor,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      icon: Icon(buttonIcon, color: Colors.white),
      label: Text(
        buttonText,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Colors.white,
        ),
      ),
    );
  }
}