import 'package:flutter/material.dart';
import 'package:project/screen/welcome.dart';

class OnboardingScreen extends StatefulWidget {
  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: SizedBox.shrink(),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => WelcomeScreen()),
              );
            },
            child: Text(
              'ข้าม',
              style: TextStyle(
                fontSize: 16,
                color: Colors.blueAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (page) {
                setState(() {
                  _currentPage = page;
                });
              },
              children: [
                OnboardingPage(
                  title: 'ยินดีต้อนรับ!',
                  description: '''
"จงตั้งเป้าหมายและให้มันเป็นแรงบันดาลใจในการทำให้ชีวิตของคุณดีขึ้น"

สร้างเป้าหมายใหม่เพื่อเปลี่ยนแปลงชีวิตของคุณให้ดียิ่งขึ้น
ด้วยฟีเจอร์ที่ช่วยให้คุณติดตามความคืบหน้าได้อย่างง่ายดาย
คุณสามารถกรอกข้อมูลต่าง ๆ เช่น ชื่อเป้าหมาย หมวดหมู่ วันที่เริ่มต้นและสิ้นสุด เวลาเริ่มต้นและสิ้นสุด
รวมถึงระบบรางวัลและข้อความส่งเสริมเพื่อให้คุณมีกำลังใจในการบรรลุเป้าหมาย

หากคุณต้องการแชร์ข้อมูลเป้าหมายกับคนอื่น ๆ ก็สามารถสร้าง QR Code สำหรับเป้าหมายของคุณได้
และเมื่อคุณทำเป้าหมายสำเร็จแล้ว จะมีการแสดงผล Confetti เพื่อเฉลิมฉลองความสำเร็จ!
                  ''',
                  image: Icons.access_alarm,
                ),
                OnboardingPage(
                  title: 'เริ่มต้นใช้งาน',
                  description: '''
ผู้ใช้จะต้องล็อกอินเข้าสู่แอปผ่าน Firebase Authentication ก่อน (โดยใช้บัญชี Google หรืออีเมล).

เมื่อเข้าสู่แอปแล้ว จะเห็นหน้าต้อนรับพร้อมกับการแสดงข้อมูลเป้าหมายต่าง ๆ ที่ตั้งไว้.

การสร้างและติดตามเป้าหมาย:

ผู้ใช้สามารถเพิ่มเป้าหมายใหม่ได้จากหน้าสร้างเป้าหมาย และตั้งค่าวัตถุประสงค์ เช่น วันครบกำหนด และสถานะของเป้าหมาย.

แอปจะติดตามสถานะของเป้าหมายให้แสดงผลว่าได้บรรลุเป้าหมายหรือยัง (สำเร็จแล้ว หรือ ยังไม่ได้ทำ).
                  ''',
                  image: Icons.add_task,
                ),
                OnboardingPage(
                  title: 'การแจ้งเตือนและการออกจากระบบ',
                  description: '''
การแจ้งเตือน:

ผู้ใช้จะได้รับการแจ้งเตือนเมื่อเป้าหมายที่ตั้งไว้ใกล้ครบกำหนด ไม่ว่าจะเป็นวันครบกำหนดหรือภายใน 2 วัน.

การออกจากระบบ:

เมื่อเสร็จสิ้นการใช้งาน ผู้ใช้สามารถออกจากระบบได้จากเมนูด้านข้าง เพื่อความปลอดภัยในการใช้งาน.
                  ''',
                  image: Icons.notifications,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () {
                    if (_currentPage > 0) {
                      _pageController.previousPage(
                        duration: Duration(milliseconds: 300),
                        curve: Curves.easeIn,
                      );
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  child: Text(
                    'ย้อนกลับ',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.blueAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (_currentPage == 2) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => WelcomeScreen()),
                      );
                    } else {
                      _pageController.nextPage(
                        duration: Duration(milliseconds: 300),
                        curve: Curves.easeIn,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    primary: Colors.blueAccent,
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    _currentPage == 2 ? 'เริ่มใช้งาน' : 'ถัดไป',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingPage extends StatelessWidget {
  final String title;
  final String description;
  final IconData image;

  OnboardingPage({
    required this.title,
    required this.description,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            image,
            size: 100.0,
            color: Colors.blueAccent,
          ),
          SizedBox(height: 40),
          Text(
            title,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Colors.blueAccent,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black87,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
