import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:project/screen/home.dart';


class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final auth = FirebaseAuth.instance;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  
  bool isEditing = false;

  @override
  void initState() {
    super.initState();
    final user = auth.currentUser;
    if (user != null) {
      nameController.text = user.displayName ?? "ไม่ทราบ";
      emailController.text = user.email ?? "";
    }
  }

  Future<void> updateProfile() async {
    try {
      final user = auth.currentUser;
      if (user != null) {
        await user.updateDisplayName(nameController.text);
        if (passwordController.text.isNotEmpty) {
          await user.updatePassword(passwordController.text);
        }
        await user.reload();
        setState(() {
          isEditing = false;
        });
        Fluttertoast.showToast(msg: "อัปเดตข้อมูลสำเร็จ");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "เกิดข้อผิดพลาด: ${e.toString()}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('บัญชีผู้ใช้', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.blueAccent,
                      child: Icon(Icons.person, size: 60, color: Colors.white),
                    ),
                    SizedBox(height: 10),
                    Text(
                      isEditing ? "แก้ไขข้อมูลของคุณ" : "ข้อมูลส่วนตัว",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 15),
                    buildTextField("ชื่อของคุณ", nameController, isEditing),
                    buildTextField("อีเมลของคุณ", emailController, false),
                    buildTextField("รหัสผ่าน (เปลี่ยนใหม่)", passwordController, isEditing, obscureText: true),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            isEditing
                ? ElevatedButton.icon(
                    onPressed: updateProfile,
                    icon: Icon(Icons.save),
                    label: Text('บันทึก'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  )
                : ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        isEditing = true;
                      });
                    },
                    icon: Icon(Icons.edit),
                    label: Text('แก้ไขข้อมูล'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                        backgroundColor: Color.fromARGB(255, 221, 210, 17),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () async {
                await auth.signOut();
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomeScreen()));
              },
              icon: Icon(Icons.logout),
              label: Text('ออกจากระบบ'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTextField(String label, TextEditingController controller, bool enabled, {bool obscureText = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        enabled: enabled,
        obscureText: obscureText,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: true,
          fillColor: Colors.grey[200],
        ),
      ),
    );
  }
}
