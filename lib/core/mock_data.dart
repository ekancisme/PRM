import '../models/user_model.dart';
import '../models/trainer_model.dart';
import '../models/booking_model.dart';
import '../models/package_model.dart';
import '../models/progress_model.dart';
import '../models/notification_model.dart';

class MockData {
  static final UserModel defaultUser = UserModel(
    uid: "mock_user_1",
    name: "John Doe",
    email: "john.doe@gymmate.com",
    phone: "+1 (555) 000-1234",
    memberTier: "Gold Member",
    joinDate: DateTime(2024, 1, 12),
    expiryDate: DateTime.now().add(const Duration(days: 24)), // Shows 24 Days Remaining
  );

  static final List<TrainerModel> trainers = [
    TrainerModel(
      id: "trainer_1",
      name: "Sarah Miller",
      specialty: "Strength Coach",
      rating: 4.9,
      status: "Available Today",
      categories: ["Muscle Gain", "Cardio"],
      avatarUrl: "https://images.unsplash.com/photo-1548690312-e3b507d8c110?q=80&w=200",
    ),
    TrainerModel(
      id: "trainer_2",
      name: "David Chen",
      specialty: "HIIT Specialist",
      rating: 4.8,
      status: "Next: 2 PM",
      categories: ["Cardio", "Weight Loss"],
      avatarUrl: "https://images.unsplash.com/photo-1567013127542-490d757e51fc?q=80&w=200",
    ),
    TrainerModel(
      id: "trainer_3",
      name: "Elena Rodriguez",
      specialty: "Yoga & Mobility",
      rating: 5.0,
      status: "Off-duty",
      categories: ["Yoga"],
      avatarUrl: "https://images.unsplash.com/photo-1544005313-94ddf0286df2?q=80&w=200",
    ),
  ];

  static final List<BookingModel> bookings = [
    BookingModel(
      id: "booking_1",
      userId: "mock_user_1",
      trainerId: "trainer_1",
      trainerName: "Alex Rivera",
      specialty: "Strength & Conditioning",
      dateTime: DateTime.now().add(const Duration(days: 1, hours: 2)), // Tomorrow
      status: "Upcoming",
    ),
    BookingModel(
      id: "booking_2",
      userId: "mock_user_1",
      trainerId: "trainer_2",
      trainerName: "Sarah Jenkins",
      specialty: "HIIT & Endurance",
      dateTime: DateTime.now().add(const Duration(days: 2, hours: 4)), // Day after tomorrow
      status: "Upcoming",
    ),
    BookingModel(
      id: "booking_completed_1",
      userId: "mock_user_1",
      trainerId: "trainer_1",
      trainerName: "Alex Rivera",
      specialty: "Strength & Conditioning",
      dateTime: DateTime.now().subtract(const Duration(days: 3)),
      status: "Completed",
    ),
    BookingModel(
      id: "booking_completed_2",
      userId: "mock_user_1",
      trainerId: "trainer_2",
      trainerName: "Sarah Jenkins",
      specialty: "HIIT & Endurance",
      dateTime: DateTime.now().subtract(const Duration(days: 6)),
      status: "Completed",
    ),
    BookingModel(
      id: "booking_completed_3",
      userId: "mock_user_1",
      trainerId: "trainer_1",
      trainerName: "Alex Rivera",
      specialty: "Strength & Conditioning",
      dateTime: DateTime.now().subtract(const Duration(days: 9)),
      status: "Completed",
    ),
  ];

  static final List<PackageModel> packages = [
    // Monthly
    PackageModel(
      id: "pkg_monthly_starter",
      title: "Starter Core",
      price: 29.00,
      description: "Perfect for those starting their fitness journey with essential access.",
      features: ["Standard Equipment", "Locker Room Access", "No Personal Training"],
      isPopular: false,
      interval: "Monthly",
    ),
    PackageModel(
      id: "pkg_monthly_pro",
      title: "Pro Fitness",
      price: 49.00,
      description: "Our most versatile plan for serious athletes and routine grinders.",
      features: ["24/7 Premium Access", "All Yoga & HIIT Classes", "1 Monthly Trainer Session"],
      isPopular: true,
      interval: "Monthly",
    ),
    PackageModel(
      id: "pkg_monthly_elite",
      title: "Elite Recovery",
      price: 89.00,
      description: "The ultimate luxury experience including spa and recovery perks.",
      features: ["Spa & Sauna Unlimited", "Weekly 1:1 Personal Trainer", "Guest Passes Included"],
      isPopular: false,
      interval: "Monthly",
    ),
    // Quarterly
    PackageModel(
      id: "pkg_quarterly_starter",
      title: "Starter Core",
      price: 79.00,
      description: "Perfect for those starting their fitness journey with essential access.",
      features: ["Standard Equipment", "Locker Room Access", "No Personal Training"],
      isPopular: false,
      interval: "Quarterly",
    ),
    PackageModel(
      id: "pkg_quarterly_pro",
      title: "Pro Fitness",
      price: 135.00,
      description: "Our most versatile plan for serious athletes and routine grinders.",
      features: ["24/7 Premium Access", "All Yoga & HIIT Classes", "1 Monthly Trainer Session"],
      isPopular: true,
      interval: "Quarterly",
    ),
    PackageModel(
      id: "pkg_quarterly_elite",
      title: "Elite Recovery",
      price: 239.00,
      description: "The ultimate luxury experience including spa and recovery perks.",
      features: ["Spa & Sauna Unlimited", "Weekly 1:1 Personal Trainer", "Guest Passes Included"],
      isPopular: false,
      interval: "Quarterly",
    ),
    // Yearly
    PackageModel(
      id: "pkg_yearly_starter",
      title: "Starter Core",
      price: 279.00,
      description: "Perfect for those starting their fitness journey with essential access.",
      features: ["Standard Equipment", "Locker Room Access", "No Personal Training"],
      isPopular: false,
      interval: "Yearly",
    ),
    PackageModel(
      id: "pkg_yearly_pro",
      title: "Pro Fitness",
      price: 469.00,
      description: "Our most versatile plan for serious athletes and routine grinders.",
      features: ["24/7 Premium Access", "All Yoga & HIIT Classes", "1 Monthly Trainer Session"],
      isPopular: true,
      interval: "Yearly",
    ),
    PackageModel(
      id: "pkg_yearly_elite",
      title: "Elite Recovery",
      price: 859.00,
      description: "The ultimate luxury experience including spa and recovery perks.",
      features: ["Spa & Sauna Unlimited", "Weekly 1:1 Personal Trainer", "Guest Passes Included"],
      isPopular: false,
      interval: "Yearly",
    ),
  ];

  static final List<ProgressModel> progressLogs = [
    ProgressModel(
      id: "log_1",
      userId: "mock_user_1",
      weight: 82.0,
      bmi: 24.5,
      bodyFat: 17.5,
      notes: "Started fitness routine. Focus on clean eating.",
      date: DateTime.now().subtract(const Duration(days: 90)),
    ),
    ProgressModel(
      id: "log_2",
      userId: "mock_user_1",
      weight: 80.8,
      bmi: 24.1,
      bodyFat: 17.1,
      notes: "Weight dropping. Strength levels increasing.",
      date: DateTime.now().subtract(const Duration(days: 60)),
    ),
    ProgressModel(
      id: "log_3",
      userId: "mock_user_1",
      weight: 79.7,
      bmi: 23.8,
      bodyFat: 16.7,
      notes: "Consistent training with Alex. Body fat dropping.",
      date: DateTime.now().subtract(const Duration(days: 30)),
    ),
    ProgressModel(
      id: "log_4",
      userId: "mock_user_1",
      weight: 78.5,
      bmi: 23.4,
      bodyFat: 16.2,
      notes: "Hit target weight! BMI is in the normal range.",
      date: DateTime.now(),
    ),
  ];

  static final List<NotificationModel> notifications = [
    NotificationModel(
      id: "notif_1",
      userId: "mock_user_1",
      title: "Membership Active",
      body: "Welcome to GymMate! Your Gold membership is active.",
      date: DateTime.now().subtract(const Duration(days: 2)),
      isRead: false,
    ),
    NotificationModel(
      id: "notif_2",
      userId: "mock_user_1",
      title: "Session Booked",
      body: "Your session with Trainer Alex Rivera is scheduled.",
      date: DateTime.now().subtract(const Duration(hours: 4)),
      isRead: true,
    ),
  ];
}
