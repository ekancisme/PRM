import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../models/booking_model.dart';
import '../trainer/trainer_booking_screen.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({Key? key}) : super(key: key);

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  DateTime _selectedDate = DateTime.now();
  late List<DateTime> _weekDays;

  @override
  void initState() {
    super.initState();
    _generateWeekDays();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<AuthProvider>(context, listen: false).userModel;
      if (user != null) {
        Provider.of<ScheduleProvider>(context, listen: false).fetchBookings(user.uid);
      }
    });
  }

  void _generateWeekDays() {
    final now = DateTime.now();
    // Start from 3 days ago, showing 7 days total
    _weekDays = List.generate(7, (index) => now.add(Duration(days: index - 3)));
  }

  void _handleCancel(String bookingId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: AppRadius.baseBorder),
          title: const Text("Cancel Workout?"),
          content: const Text("Are you sure you want to cancel this trainer slot? This cannot be undone."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Keep Slot", style: TextStyle(color: AppColors.onSurfaceVariant)),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                final success = await Provider.of<ScheduleProvider>(context, listen: false).cancelSession(bookingId);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(success ? "Workout cancelled successfully." : "Error cancelling session."),
                      backgroundColor: success ? AppColors.secondary : AppColors.error,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              child: const Text("Cancel Slot"),
            ),
          ],
        );
      },
    );
  }

  void _handleReschedule(String bookingId, DateTime oldDateTime) async {
    // Open DatePicker first
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: oldDateTime.isAfter(DateTime.now()) ? oldDateTime : DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );

    if (pickedDate == null) return;

    // Open TimePicker next
    if (!mounted) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(oldDateTime),
    );

    if (pickedTime == null) return;

    final newDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    if (!mounted) return;
    final success = await Provider.of<ScheduleProvider>(context, listen: false)
        .rescheduleSession(bookingId, newDateTime);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? "Workout slot moved to ${DateFormat('MMM dd, hh:mm a').format(newDateTime)}." : "Error moving slot."),
          backgroundColor: success ? AppColors.secondary : AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = context.watch<ScheduleProvider>();
    final upcoming = scheduleProvider.upcomingBookings;
    final completed = scheduleProvider.completedBookings;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          "My Schedule",
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppColors.primary, size: 28),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TrainerBookingScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Calendar Week Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    DateFormat('MMMM yyyy').format(_selectedDate),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.onSurface),
                  ),
                  const Text("Week View", style: TextStyle(color: AppColors.outline, fontSize: 13)),
                ],
              ),
            ),
            Container(
              height: 96,
              padding: const EdgeInsets.only(left: AppSpacing.md, bottom: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _weekDays.length,
                itemBuilder: (context, index) {
                  final day = _weekDays[index];
                  final isSelected = day.day == _selectedDate.day && day.month == _selectedDate.month;
                  final isToday = day.day == DateTime.now().day && day.month == DateTime.now().month;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDate = day;
                      });
                    },
                    child: Container(
                      width: 58,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.white,
                        borderRadius: AppRadius.baseBorder,
                        border: Border.all(
                          color: isToday 
                              ? AppColors.primary.withOpacity(0.5) 
                              : AppColors.outlineVariant.withOpacity(0.3),
                          width: isToday ? 2 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                )
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            DateFormat('E').format(day).toUpperCase(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white70 : AppColors.outline,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "${day.day}",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: isSelected ? Colors.white : AppColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Tab contents
            Expanded(
              child: DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
                      ),
                      child: const TabBar(
                        indicatorColor: AppColors.primary,
                        labelColor: AppColors.primary,
                        unselectedLabelColor: AppColors.onSurfaceVariant,
                        indicatorSize: TabBarIndicatorSize.tab,
                        tabs: [
                          Tab(text: "Upcoming"),
                          Tab(text: "History"),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: scheduleProvider.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : TabBarView(
                              children: [
                                _buildUpcomingList(upcoming),
                                _buildHistoryList(completed),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingList(List<BookingModel> list) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 48, color: AppColors.outline.withOpacity(0.5)),
            const SizedBox(height: 16),
            const Text(
              "No upcoming sessions.",
              style: TextStyle(fontSize: 16, color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TrainerBookingScreen()),
                );
              },
              child: const Text("Book a Trainer"),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final booking = list[index];
        final formattedDate = DateFormat('EEEE, MMM d').format(booking.dateTime);
        final formattedTime = DateFormat('hh:mm a').format(booking.dateTime);

        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formattedDate,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        formattedTime,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      child: const Icon(Icons.person, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking.trainerName,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          booking.specialty,
                          style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => _handleCancel(booking.id),
                      child: const Text(
                        "Cancel Session",
                        style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () => _handleReschedule(booking.id, booking.dateTime),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      child: const Text("Reschedule"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHistoryList(List<BookingModel> list) {
    if (list.isEmpty) {
      return Center(
        child: Text(
          "No session history found.",
          style: TextStyle(color: AppColors.onSurfaceVariant),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final booking = list[index];
        final formattedDate = DateFormat('MMM dd, yyyy').format(booking.dateTime);
        final isCancelled = booking.status == "Cancelled";

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isCancelled 
                  ? AppColors.error.withOpacity(0.1) 
                  : AppColors.secondary.withOpacity(0.1),
              child: Icon(
                isCancelled ? Icons.close : Icons.check,
                color: isCancelled ? AppColors.error : AppColors.secondary,
              ),
            ),
            title: Text(
              booking.trainerName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text("${booking.specialty} • $formattedDate"),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isCancelled 
                    ? AppColors.error.withOpacity(0.1) 
                    : AppColors.secondary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                booking.status,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isCancelled ? AppColors.error : AppColors.secondary,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
