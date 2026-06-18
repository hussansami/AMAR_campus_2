import 'package:flutter/material.dart';

class AllNotificationsPage extends StatelessWidget {
  const AllNotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F111A),
      appBar: AppBar(
        title: const Text("All Alerts"),
        backgroundColor: Colors.transparent,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: 3,
        itemBuilder: (context, index) {
          return ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.orangeAccent,
              child: Icon(Icons.campaign, color: Colors.black),
            ),
            title: const Text(
              "Math Classroom",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: const Text(
              "New announcement posted by teacher.",
              style: TextStyle(color: Colors.white70),
            ),
            trailing: const Text(
              "10:00 AM",
              style: TextStyle(color: Colors.white30),
            ),
          );
        },
      ),
    );
  }
}
