import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:neopop/neopop.dart';

import 'file_complaint_screen.dart';
import 'user_complaints_screen.dart';
import 'login_screen.dart';
import '../services/auth_services.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void logout(BuildContext context) async {
    await AuthService().logoutUser();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = AuthService().getCurrentUser()?.email ?? 'No Email';

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Welcome', style: GoogleFonts.poppins(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () => logout(context),
          ),
        ],
      ),
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white10,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Logged in as:',
                style: GoogleFonts.poppins(color: Colors.white60, fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text(
                userEmail,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 30),

              NeoPopTiltedButton(
                isFloating: true,
                onTapUp: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const FileComplaintScreen(),
                    ),
                  );
                },
                decoration: const NeoPopTiltedButtonDecoration(
                  color: Colors.deepPurple,
                  plunkColor: Colors.black,
                  shadowColor: Colors.deepPurpleAccent,
                  showShimmer: true,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40.0,
                    vertical: 15,
                  ),
                  child: Text(
                    "📝 File a Complaint",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              NeoPopTiltedButton(
                isFloating: true,
                onTapUp: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const UserComplaintsScreen(),
                    ),
                  );
                },
                decoration: const NeoPopTiltedButtonDecoration(
                  color: Colors.teal,
                  plunkColor: Colors.black,
                  shadowColor: Colors.tealAccent,
                  showShimmer: true,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40.0,
                    vertical: 15,
                  ),
                  child: Text(
                    "📋 View My Complaints",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
