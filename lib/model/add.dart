class Goal {
  String? title; // ชื่อเป้าหมาย
  String? category; // หมวดหมู่
  DateTime? startDate, endDate; // วันที่เริ่ม - วันที่สิ้นสุด
  String? goalType; // ประเภทของเป้าหมาย
  List<String>? milestones; // เป้าหมายย่อย
  int? priorityLevel; // ระดับความสำคัญ (เช่น 1-5)
  bool? notifications; // การแจ้งเตือน
  String? encouragementMessage; // ข้อความให้กำลังใจ
  String? rewardSystem; // ระบบรางวัล
  bool? isPrivate; // โหมดส่วนตัวหรือแชร์ให้เพื่อน

  Goal({
    this.title,
    this.category,
    this.startDate,
    this.endDate,
    this.goalType,
    this.milestones,
    this.priorityLevel,
    this.notifications,
    this.encouragementMessage,
    this.rewardSystem,
    this.isPrivate,
  });
}
