import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:project/model/profile.dart';
import 'package:project/screen/loading.dart';
import 'package:project/screen/register.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();
  Profile profile = Profile();
  bool isLoading = false;

  final Future<FirebaseApp> firebase = Firebase.initializeApp(
    options: FirebaseOptions(
        apiKey: "AIzaSyCgFbI1knDNRtYE0a05nZd755HgQkTWssU",
        authDomain: "project-79330.firebaseapp.com",
        projectId: "project-79330",
        storageBucket: "project-79330.firebasestorage.app",
        messagingSenderId: "459168539094",
        appId: "1:459168539094:web:68e848ef0b64a6f7f6c477",
        measurementId: "G-YP7B9K5FBQ"),
  );

  Future<void> login(String email, String password) async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      String userId = userCredential.user!.uid;
      DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
      print("User data: \${userDoc.data()}");

      Fluttertoast.showToast(msg: 'เข้าสู่ระบบสำเร็จ');
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Loading()));
    } catch (e) {
      print("Error logging in: \$e");
      Fluttertoast.showToast(msg: 'เข้าสู่ระบบล้มเหลว: \$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: firebase,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text('ข้อผิดพลาด')),
            body: Center(child: Text('${snapshot.error}')),
          );
        }
        if (snapshot.connectionState == ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(title: Text('เข้าสู่ระบบ'), backgroundColor: Colors.blue),
            body: Container(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('อีเมล', style: TextStyle(fontSize: 20, color: Colors.blue)),
                      SizedBox(height: 10),
                      TextFormField(
                        validator: MultiValidator([
                          RequiredValidator(errorText: 'กรุณาป้อนอีเมล'),
                          EmailValidator(errorText: 'รูปแบบอีเมลไม่ถูกต้อง')
                        ]),
                        keyboardType: TextInputType.emailAddress,
                        onSaved: (email) {
                          profile.email = email ?? '';
                        },
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          hintText: 'ใส่อีเมลของคุณ',
                        ),
                      ),
                      SizedBox(height: 20),
                      Text('รหัสผ่าน', style: TextStyle(fontSize: 20, color: Colors.blue)),
                      SizedBox(height: 10),
                      TextFormField(
                        obscureText: true,
                        validator: RequiredValidator(errorText: 'กรุณาป้อนรหัสผ่าน'),
                        onSaved: (password) {
                          profile.password = password ?? '';
                        },
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          hintText: 'รหัสผ่านของคุณ',
                        ),
                      ),
                      SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            if (formKey.currentState!.validate()) {
                              formKey.currentState!.save();
                              setState(() => isLoading = true);
                              await Future.delayed(Duration(seconds: 1));
                              await login(profile.email.toString(), profile.password.toString());
                              setState(() => isLoading = false);
                            }
                          },
                          icon: Icon(Icons.login_rounded),
                          label: isLoading
                              ? CircularProgressIndicator()
                              : Text('เข้าสู่ระบบ', style: TextStyle(fontSize: 20)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            padding: EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      SizedBox(height: 15),
                      Center(
                        child: TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => RegisterScreen()),
                            );
                          },
                          child: Text('ยังไม่มีบัญชี? สมัครสมาชิก', style: TextStyle(color: Colors.blue, fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        return Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}
