import 'package:flutter/material.dart';
import 'auth_choice_screen.dart';

class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 1400), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => AuthChoiceScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: Color(0xFFFFEAF0),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                Icons.card_travel,
                size: 64,
                color: Color(0xFFFF7BB5),
              ),
            ),
            SizedBox(height: 18),
            Text(
              'Trips',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.grey[900],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
