import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Reference to your specific fish tank document
    final DocumentReference tankRef = FirebaseFirestore.instance
        .collection('fish')
        .doc('123456');

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF004e92), Color(0xFF000428)],
          ),
        ),
        child: SafeArea(
          child: StreamBuilder<DocumentSnapshot>(
            stream: tankRef.snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.cyanAccent),
                );
              }

              var data = snapshot.data!.data() as Map<String, dynamic>;
              int tankLevel = data['tank_level'] ?? 0;
              bool waterPump = data['Water_pump'] ?? false;
              bool servoMotor = data['servo_Motor'] ?? false;

              return Column(
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 20),

                  // Water Level Card
                  _buildWaterLevelCard(tankLevel),

                  const SizedBox(height: 20),

                  // Controls Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        _buildControlCard(
                          "Water Pump",
                          waterPump,
                          Icons.waves,
                          (val) => tankRef.update({'Water_pump': val}),
                        ),
                        const SizedBox(width: 15),
                        _buildControlCard(
                          "Fish Feeder",
                          servoMotor,
                          Icons.settings_input_component,
                          (val) => tankRef.update({'servo_Motor': val}),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "My Aquarium",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "ID: 123456 • Connected",
                style: TextStyle(color: Colors.cyanAccent, fontSize: 12),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white70),
            onPressed: () => FirebaseAuth.instance.signOut().then(
              (_) => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaterLevelCard(int level) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          const Text(
            "Water Level",
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 15),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 150,
                width: 150,
                child: CircularProgressIndicator(
                  value: level / 100,
                  strokeWidth: 12,
                  backgroundColor: Colors.white10,
                  color: Colors.cyanAccent,
                ),
              ),
              Column(
                children: [
                  Text(
                    "$level%",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    "Capacity",
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControlCard(
    String title,
    bool isOn,
    IconData icon,
    Function(bool) onChanged,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isOn
              ? Colors.cyanAccent.withOpacity(0.2)
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: isOn ? Colors.cyanAccent : Colors.white10),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isOn ? Colors.cyanAccent : Colors.white38,
              size: 40,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Switch(
              value: isOn,
              activeColor: Colors.cyanAccent,
              onChanged: onChanged,
            ),
            Text(
              isOn ? "ON" : "OFF",
              style: TextStyle(
                color: isOn ? Colors.cyanAccent : Colors.white38,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
