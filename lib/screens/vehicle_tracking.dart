import 'package:flutter/material.dart';

class EarningsPayoutPage extends StatelessWidget {
  const EarningsPayoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Light theme
      appBar: AppBar(
        title: const Text("Earnings & Payouts"),
        backgroundColor: Colors.lightBlue, // Header color
        foregroundColor: Colors.white, // Text color
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Total Earnings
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
                    "Total Earnings",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "₹ 3274", // Example earnings
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue.shade900),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 🔹 Recent Trips Earnings
            const Text(
              "Trip-wise Earnings",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: ListView(
                children: [
                  _buildEarningsTile("Trip #12345", "₹ 500", "Completed"),
                  _buildEarningsTile("Trip #12346", "₹ 700", "Completed"),
                  _buildEarningsTile("Trip #12347", "₹ 245", "Completed"),
                  _buildEarningsTile("Trip #12348", "₹ 640", "Completed"),
                  _buildEarningsTile("Trip #12349", "₹ 410", "Completed"),
                ],
              ),
            ),

            // 🔹 Withdraw Request Button
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  // Withdraw request logic here
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Withdraw request submitted!")),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade900,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text("Request Withdrawal", style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 Helper Widget for Trip Earnings List
  Widget _buildEarningsTile(String tripId, String amount, String status) {
    return Card(
      color: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        title: Text(tripId, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        subtitle: Text("Status: $status", style: TextStyle(color: status == "Completed" ? Colors.green : Colors.orange)),
        trailing: Text(amount, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
      ),
    );
  }
}
