import 'package:flutter/material.dart';

class MaintenancePage extends StatelessWidget {
  const MaintenancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Light theme
      appBar: AppBar(
        title: const Text("Vehicle Maintenance"),
        backgroundColor: Colors.lightBlue, // Header color
        foregroundColor: Colors.white, // Text color
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🚛 Vehicle Health Status
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.lightBlue.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Vehicle Health",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green, size: 24),
                      const SizedBox(width: 10),
                      Text(
                        "Good Condition", // Example placeholder
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue.shade900),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 🔧 Upcoming Service Schedule
            const Text(
              "Upcoming Service Schedule",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            const SizedBox(height: 10),
            Card(
              color: Colors.white,
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: const ListTile(
                leading: Icon(Icons.calendar_today, color: Colors.blue),
                title: Text("Next Service Date: 25 March 2025"),
                subtitle: Text("Oil Change, Brake Inspection"),
              ),
            ),
            const SizedBox(height: 20),

            // 🔹 Maintenance History
            const Text(
              "Recent Maintenance History",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: ListView(
                children: [
                  _buildMaintenanceTile("12 March 2025", "Oil Change & Tire Rotation", "₹ 3,500"),
                  _buildMaintenanceTile("05 February 2025", "Brake Pad Replacement", "₹ 7,200"),
                  _buildMaintenanceTile("20 January 2025", "Engine Check & Tune-up", "₹ 5,000"),
                ],
              ),
            ),

            // 🔹 Request Service Button
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  // Request Service Logic
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Service request submitted!")),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade900,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text("Request Service", style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 📌 Helper Widget for Maintenance History
  Widget _buildMaintenanceTile(String date, String service, String cost) {
    return Card(
      color: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: const Icon(Icons.car_repair, color: Colors.blue),
        title: Text(service, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        subtitle: Text("Date: $date"),
        trailing: Text(cost, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
      ),
    );
  }
}
