import 'package:flutter/material.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: Colors.grey[100], // Light background color
      child: GridView.count(
        crossAxisCount: 2, // Two columns
        crossAxisSpacing: 16.0, // Spacing between columns
        mainAxisSpacing: 16.0, // Spacing between rows
        childAspectRatio: 1.0, // Square cards (width = height)
        shrinkWrap: true, // Prevent GridView from taking infinite height
        physics: const NeverScrollableScrollPhysics(), // Disable scrolling
        children: [
          _buildStatCard(
            icon: Icons.local_florist,
            value: "0",
            label: "Total Harvests",
            color: Colors.green[100]!,
            iconColor: Colors.green[600]!,
          ),
          _buildStatCard(
            icon: Icons.attach_money,
            value: "LKR 0",
            label: "Total Earnings",
            color: Colors.blue[100]!,
            iconColor: Colors.blue[600]!,
          ),
          _buildStatCard(
            icon: Icons.local_shipping,
            value: "0",
            label: "Pending Pickups",
            color: Colors.orange[100]!,
            iconColor: Colors.orange[600]!,
          ),
          _buildStatCard(
            icon: Icons.check_circle,
            value: "0",
            label: "Completed",
            color: Colors.purple[100]!,
            iconColor: Colors.purple[600]!,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required Color iconColor,
  }) {
    return Card(
      elevation: 2,
      color: color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: iconColor),
            const SizedBox(height: 8.0),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}