import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:image_picker/image_picker.dart';
import 'firebase_options.dart';

class DriverDashboardScreen extends StatefulWidget {
  const DriverDashboardScreen({super.key});

  @override
  _DriverDashboardScreenState createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends State<DriverDashboardScreen> {
  final DatabaseReference _rootRef = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: 'https://fleetio-69fb3-default-rtdb.asia-southeast1.firebasedatabase.app/',
  ).ref();

  Map<String, dynamic>? driver;
  bool isLoading = true;
  File? _pickedImage;

  @override
  void initState() {
    super.initState();
    _fetchDriverD1Data();
  }

  Future<void> _fetchDriverD1Data() async {
    try {
      final dataSnapshot = await _rootRef.child('drivers/D1').get();
      final data = dataSnapshot.value;

      if (data != null && data is Map) {
        final tripsList = data['trips'] ?? [];
        List<Map<String, dynamic>> tripsData = [];

        if (tripsList is List) {
          for (var trip in tripsList) {
            if (trip is Map) {
              tripsData.add({
                'date': trip['date'] ?? 'N/A',
                'distance': trip['distance_km'] ?? 0,
                'fare': trip['fare'] ?? 0.0,
                'from': trip['from'] ?? 'Unknown',
                'to': trip['to'] ?? 'Unknown',
              });
            }
          }
        }

        setState(() {
          driver = {
            'name': data['name'] ?? 'N/A',
            'id': data['driver_id'] ?? 'N/A',
            'vehicle': data['vehicle_id'] ?? 'N/A',
            'experience': data['experience'] ?? 'N/A',
            'rating': data['rating']?.toString() ?? 'N/A',
            'phone': data['phone'] ?? 'N/A',
            'trips': tripsData,
            'profile_photo': data['profile_photo'] ?? 'assets/default_profile.png',
          };
          isLoading = false;
        });
      } else {
        setState(() {
          driver = null;
          isLoading = false;
        });
      }
    } catch (error) {
      print('Error fetching D1: $error');
      setState(() {
        driver = null;
        isLoading = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        _pickedImage = File(picked.path);
      });
    }
  }

  Widget _buildInfoRow(String title, String value, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          if (icon != null)
            Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: Icon(icon, size: 22, color: Colors.indigo.shade700),
            ),
          Expanded(
            flex: 2,
            child: Text(
              "$title:",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTripCard(Map<String, dynamic> trip) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      shadowColor: Colors.indigo.withOpacity(0.3),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("📅 ${trip['date']}", style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text("🛣️ ${trip['from']} → ${trip['to']}"),
            Text("📏 ${trip['distance']} km"),
            Text("💰 ₹${trip['fare']}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.indigo.shade700,
        title: const Text("Driver Dashboard", style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : driver == null
          ? const Center(child: Text('Driver D1 data not found.'))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 65,
                    backgroundColor: Colors.white,
                    backgroundImage: _pickedImage != null
                        ? FileImage(_pickedImage!)
                        : AssetImage(driver!['profile_photo']) as ImageProvider,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.indigo,
                    ),
                    padding: const EdgeInsets.all(6),
                    child: const Icon(Icons.edit, size: 18, color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              driver!['name'],
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 18),
            Card(
              elevation: 4,
              margin: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildInfoRow("Driver ID", driver!['id'], icon: Icons.badge),
                    _buildInfoRow("Vehicle", driver!['vehicle'], icon: Icons.directions_car),
                    _buildInfoRow("Experience", driver!['experience'], icon: Icons.timeline),
                    _buildInfoRow("Rating", driver!['rating'], icon: Icons.star),
                    _buildInfoRow("Phone", driver!['phone'], icon: Icons.phone),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Trip History",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.indigo),
              ),
            ),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: driver!['trips'].length,
              itemBuilder: (context, index) {
                return _buildTripCard(driver!['trips'][index]);
              },
            ),
          ],
        ),
      ),
    );
  }
}
