import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int totalDoctors = 0;
  int totalPatients = 0;
  int totalAppointments = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCounts();
  }

  Future<void> fetchCounts() async {
    try {
      final response = await ApiServices.getDashboardCounts(); // API call
      if (response["success"]) {
        setState(() {
          totalDoctors = response["data"]["totalDoctors"];
          totalPatients = response["data"]["totalPatients"];
          totalAppointments = response["data"]["totalAppointments"];
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Widget _buildDashboardCard(String title, int? count, IconData icon, Color color, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 6,
        color: color.withOpacity(0.9),
        child: Container(
          height: 120,
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.white.withOpacity(0.2),
                child: Icon(icon, size: 28, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              if (count != null) ...[
                const SizedBox(height: 6),
                Text(
                  "$count",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Add Doctor",
            onPressed: () {
              Navigator.pushNamed(context, "/addDoctor");
            },
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildDashboardCard("Doctors", totalDoctors, Icons.medical_services, Colors.blueAccent, null),
            _buildDashboardCard("Patients", totalPatients, Icons.people, Colors.green, null),
            _buildDashboardCard("Upload Lab Reports", null, Icons.upload_file, Colors.orangeAccent, () {
              Navigator.pushNamed(context, "/addLabReport");
            }),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, "/addDoctor");
        },
        label: const Text("Add Doctor"),
        icon: const Icon(Icons.person_add),
        backgroundColor: Colors.teal,
      ),
    );
  }
}
