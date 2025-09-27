import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:project/screen/register.dart';
import 'package:project/screen/login.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50], // สีพื้นหลังอ่อนๆ
      appBar: AppBar(
        title: const Text("ยินดีต้อนรับ"),
        centerTitle: true,
        backgroundColor: Colors.blue[700], // สีแถบด้านบน
        foregroundColor: Colors.white, // สีตัวอักษร
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Lottie.network(
                    'https://lottie.host/0b6204df-aa67-4881-a847-292d2e007ae2/WDDzxHvwJV.json',
                    width: 400, // กำหนดขนาดภาพคงที่
                    height: 250,
                    fit: BoxFit.contain, // ปรับให้ภาพไม่ขยายเกินขนาด
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            _buildButton(
              Icons.person_add,
              "สร้างบัญชีผู้ใช้",
              Colors.blue,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => RegisterScreen()),
                );
              },
            ),
            const SizedBox(height: 15),
            _buildButton(
              Icons.login,
              "เข้าสู่ระบบ",
              Colors.blue,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(
      IconData icon, String text, Color color, VoidCallback onPressed) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, size: 24),
          label: Text(text, style: const TextStyle(fontSize: 18)),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 15),
            backgroundColor: color,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
    );
  }
}
