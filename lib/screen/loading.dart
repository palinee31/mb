import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:project/screen/splashscreen.dart';


class Loading extends StatelessWidget {
  const Loading({super.key});

  @override
  Widget build(BuildContext context) {
    // หน่วงเวลา 2 วินาทีแล้วไปที่หน้า Welcome
    Future.delayed(Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => SplashScreen()), // เปลี่ยนไปที่หน้า Welcome
      );
    });

    return Scaffold(
      body: Center(
        child: SpinKitHourGlass(
          color: Colors.blue, // สีของ spinner
          size: 50.0, // ขนาดของ spinner
        ),
      ),
    );
  }
}
