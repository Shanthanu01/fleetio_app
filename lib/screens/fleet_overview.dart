import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class DriverDashboardPage extends StatefulWidget {
  const DriverDashboardPage({super.key});

  @override
  State<DriverDashboardPage> createState() => _DriverDashboardPageState();
}

class _DriverDashboardPageState extends State<DriverDashboardPage> {
  final DatabaseReference _rootRef = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: 'https://fleetio-69fb3-default-rtdb.asia-southeast1.firebasedatabase.app/',
  ).ref();

  Map<String, dynamic>? driver;
  Map<String, dynamic>? vehicle;
  bool isLoading = true;
  File? _pickedImage;

  @override
  void initState() {
    super.initState();
    _fetchDriverAndVehicleData();
  }

  Future<void> _fetchDriverAndVehicleData() async {
    final driverSnap = await _rootRef.child("drivers/D1").get();
    final vehicleSnap = await _rootRef.child("vehicles/V1").get();

    if (driverSnap.exists && vehicleSnap.exists) {
      setState(() {
        driver = Map<String, dynamic>.from(driverSnap.value as Map);
        vehicle = Map<String, dynamic>.from(vehicleSnap.value as Map);
        isLoading = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _pickedImage = File(picked.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Driver Dashboard"),
        backgroundColor: Colors.blue.shade900,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildNotificationCard(),
              const SizedBox(height: 20),
              _buildProfileCard(),
              const SizedBox(height: 20),
              _buildActiveTripCard(),
              const SizedBox(height: 20),
              _buildVehicleCard(),
              const SizedBox(height: 20),
              _buildQuickActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: GestureDetector(
          onTap: _pickImage,
          child: CircleAvatar(
            radius: 32,
            backgroundImage: _pickedImage != null
                ? FileImage(_pickedImage!)
                : const AssetImage("assets/default_profile.png") as ImageProvider,
          ),
        ),
        title: Text(driver?['name'] ?? 'Driver Name',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        subtitle: Text("📍 Velachery Phoenix Mall\n📞 ${driver?['phone'] ?? 'Phone'}"),
      ),
    );
  }

  Widget _buildActiveTripCard() {
    return Container(
      width: double.infinity, // You can set a specific width here as well
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        color: Colors.lightBlue.shade100,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("🛣 Active Trip", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text("Assigned Trip: Anna Nagar Tower", style: TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              const Text("💰 Monthly Earnings: ₹3274",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade900,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("Mark Trip as Completed", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVehicleCard() {
    return Container(
      width: double.infinity, // Set the width of the container to be wide enough
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("🚗 Vehicle Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text("Vehicle Type: ${vehicle?['type'] ?? 'N/A'}", style: TextStyle(fontSize: 16)),
              Text("Engine Status: ${vehicle?['engine_status'] ?? 'Normal'}", style: TextStyle(fontSize: 16)),
              Text("Engine Temperature: ${vehicle?['engine_temperature']}°C", style: TextStyle(fontSize: 16)),
              Text("Total Distance: ${vehicle?['total_distance']} km", style: TextStyle(fontSize: 16)),
              Text("Last Service: ${vehicle?['last_service'] ?? 'N/A'}", style: TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade900),
                child: const Text("Vehicle Info", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildNotificationCard() {
    return Card(
      color: Colors.red.shade100,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const Icon(Icons.notifications, color: Colors.red),
        title: const Text("New Trip Assigned"),
        subtitle: const Text("Check your trips section for more info"),
        trailing: TextButton(
          onPressed: () {},
          child: const Text("View", style: TextStyle(color: Colors.red)),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _actionButton(Icons.history, "History"),
        _actionButton(Icons.attach_money, "Earnings"),
        _actionButton(Icons.settings, "Maintenance"),
        _actionButton(Icons.support_agent, "Support"),
      ],
    );
  }

  Widget _actionButton(IconData icon, String label) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Icon(icon, color: Colors.blue.shade900),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
      ],
    );
  }
}
