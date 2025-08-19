import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'firebase_options.dart';

class TripHistoryScreen extends StatefulWidget {
  const TripHistoryScreen({super.key});

  @override
  State<TripHistoryScreen> createState() => _TripHistoryScreenState();
}

class _TripHistoryScreenState extends State<TripHistoryScreen> {
  final DatabaseReference _rootRef = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
    'https://fleetio-69fb3-default-rtdb.asia-southeast1.firebasedatabase.app/',
  ).ref();

  List<dynamic>? trips;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTripHistory();
  }

  Future<void> _fetchTripHistory() async {
    try {
      final snapshot = await _rootRef.child("drivers/D1/trips").get();
      if (snapshot.exists) {
        final tripList = List<dynamic>.from(snapshot.value as List);
        setState(() {
          trips = tripList;
          isLoading = false;
        });
      } else {
        setState(() {
          trips = [];
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching trip history: $e");
      setState(() {
        trips = [];
        isLoading = false;
      });
    }
  }

  Widget _buildTripCard(Map trip, int index) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          )
        ],
      ),
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.directions_car, color: Colors.indigo, size: 24),
              const SizedBox(width: 10),
              Text(
                "Trip #${index + 1}",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.indigo,
                ),
              ),
            ],
          ),
          const Divider(height: 24, thickness: 1),
          _infoRow(Icons.calendar_today, "Date", trip['date']),
          _infoRow(Icons.location_on_outlined, "Pickup", trip['from']),
          _infoRow(Icons.flag, "Drop", trip['to']),
          _infoRow(Icons.map_outlined, "Distance", "${trip['distance_km']} km"),
          _infoRow(Icons.timer_outlined, "Duration", "${trip['duration_hr']} hr"),
          _infoRow(Icons.attach_money, "Fare", "₹${trip['fare']}"),
          _infoRow(Icons.check_circle_outline, "Status", trip['status']),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.indigoAccent, size: 20),
          const SizedBox(width: 12),
          Text(
            "$label:",
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value ?? "N/A",
              style: const TextStyle(fontSize: 16, color: Colors.black87),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: const [
          Icon(Icons.history, color: Colors.indigo, size: 28),
          SizedBox(width: 8),
          Text(
            "Trip History",
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.indigo,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text('Trip History'),
        backgroundColor: Colors.indigo,
        elevation: 2,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : trips == null || trips!.isEmpty
          ? const Center(
        child: Text(
          "No trip history found.",
          style: TextStyle(fontSize: 18, color: Colors.black54),
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _header(),
            const SizedBox(height: 8),
            ...trips!.asMap().entries.map(
                  (entry) => _buildTripCard(
                Map<String, dynamic>.from(entry.value),
                entry.key,
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
