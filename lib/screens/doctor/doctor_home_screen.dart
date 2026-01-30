import 'package:flutter/material.dart';
import 'package:testing/screens/doctor/add_prescription_screen.dart';
import 'package:testing/screens/doctor/view_doctor_prescription_screen.dart';
import 'doctor_appointment_list.dart';

class DoctorDashboardScreen extends StatelessWidget {
  const DoctorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B2E3F), // Dark teal base
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Doctor Dashboard",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              // TODO: Handle doctor logout logic
              // Navigator.pushReplacement(context,
              //     MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome Doctor 👨‍⚕️',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFDF3E7), // Cream
              ),
            ),
            const SizedBox(height: 24),

            // Grid of action cards
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildDashboardCard(
                    context,
                    icon: Icons.calendar_today,
                    label: 'Appointments',
                    color: const Color(0xFF2980B9), // Blue
                    screen: const DoctorAppointmentsScreen(),
                  ),
                  _buildDashboardCard(
                    context,
                    icon: Icons.people,
                    label: 'View Prescriptions',
                    color: const Color(0xFF27AE60), // Green
                    screen: PrescriptionScreen(), // replace with Patients screen
                  ),
                  _buildDashboardCard(
                    context,
                    icon: Icons.medical_services,
                    label: 'Prescriptions',
                    color: const Color(0xFFE67E22), // Orange
                    screen: const AddPrescriptionScreen(), // replace with Prescriptions screen
                  ),
                  _buildDashboardCard(
                    context,
                    icon: Icons.message,
                    label: 'Messages',
                    color: const Color(0xFFC0392B), // Red
                    screen: const Placeholder(), // replace with Messages screen
                  ),
                  _buildDashboardCard(
                    context,
                    icon: Icons.settings,
                    label: 'Profile',
                    color: const Color(0xFF16A085), // Teal
                    screen: const Placeholder(), // replace with Profile screen
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Reusable dashboard card
  Widget _buildDashboardCard(
      BuildContext context, {
        required IconData icon,
        required String label,
        required Color color,
        required Widget screen,
      }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => screen),
        );
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
        color: color,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 40, color: Colors.white),
                const SizedBox(height: 12),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
