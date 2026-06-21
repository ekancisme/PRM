import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/trainer_provider.dart';
import '../../providers/schedule_provider.dart';
import '../shared/custom_button.dart';

class TrainerBookingScreen extends StatefulWidget {
  const TrainerBookingScreen({Key? key}) : super(key: key);

  @override
  State<TrainerBookingScreen> createState() => _TrainerBookingScreenState();
}

class _TrainerBookingScreenState extends State<TrainerBookingScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TrainerProvider>(context, listen: false).fetchTrainers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showBookingBottomSheet(dynamic trainer) {
    final user = Provider.of<AuthProvider>(context, listen: false).userModel;
    if (user == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.base)),
      ),
      builder: (context) {
        return _BookingModalContent(trainer: trainer, userId: user.uid);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final trainerProvider = context.watch<TrainerProvider>();
    final selectedCategory = trainerProvider.selectedCategory;

    // Filter coaches by category and search query
    final list = trainerProvider.filteredTrainers.where((t) {
      if (_searchQuery.isEmpty) return true;
      return t.name.toLowerCase().contains(_searchQuery) || 
             t.specialty.toLowerCase().contains(_searchQuery);
    }).toList();

    final categories = ["All Coaches", "Muscle Gain", "Cardio", "Yoga", "Weight Loss"];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          "Personal Trainers",
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: AppRadius.buttonBorder,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Search coach by name or goal...",
                    prefixIcon: const Icon(Icons.search, color: AppColors.outline),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: AppColors.outline),
                            onPressed: () => _searchController.clear(),
                          )
                        : null,
                  ),
                ),
              ),
            ),

            // Horizontal filters list
            Container(
              height: 48,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: AppSpacing.md),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final isSelected = selectedCategory == cat;

                  return GestureDetector(
                    onTap: () {
                      trainerProvider.filterCategory(cat);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : AppColors.outlineVariant.withOpacity(0.5),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          cat,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Trainers list view
            Expanded(
              child: trainerProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : list.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off, size: 48, color: AppColors.outline.withOpacity(0.5)),
                              const SizedBox(height: 16),
                              const Text("No personal trainers found."),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
                          itemCount: list.length,
                          itemBuilder: (context, index) {
                            final coach = list[index];
                            final isOffDuty = coach.status == "Off-duty";

                            return Card(
                              margin: const EdgeInsets.only(bottom: 16),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Coach Avatar Photo
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        coach.avatarUrl,
                                        width: 84,
                                        height: 84,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            width: 84,
                                            height: 84,
                                            color: AppColors.primary.withOpacity(0.1),
                                            child: const Icon(Icons.person, color: AppColors.primary, size: 36),
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                coach.name,
                                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                              ),
                                              Row(
                                                children: [
                                                  const Icon(Icons.star, color: Colors.orange, size: 16),
                                                  const SizedBox(width: 2),
                                                  Text(
                                                    "${coach.rating}",
                                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            coach.specialty,
                                            style: const TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant),
                                          ),
                                          const SizedBox(height: 8),
                                          // Status badge
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: isOffDuty 
                                                  ? AppColors.error.withOpacity(0.1) 
                                                  : AppColors.secondary.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              coach.status,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                                color: isOffDuty ? AppColors.error : AppColors.secondary,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Align(
                                            alignment: Alignment.bottomRight,
                                            child: ElevatedButton(
                                              onPressed: isOffDuty ? null : () => _showBookingBottomSheet(coach),
                                              style: ElevatedButton.styleFrom(
                                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                                textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                              ),
                                              child: const Text("Book Session"),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingModalContent extends StatefulWidget {
  final dynamic trainer;
  final String userId;

  const _BookingModalContent({Key? key, required this.trainer, required this.userId}) : super(key: key);

  @override
  State<_BookingModalContent> createState() => _BookingModalContentState();
}

class _BookingModalContentState extends State<_BookingModalContent> {
  late List<DateTime> _dates;
  DateTime? _selectedDate;
  String? _selectedTime;

  final List<String> _slots = [
    "09:00 AM",
    "10:30 AM",
    "02:00 PM",
    "03:30 PM",
    "05:00 PM",
  ];

  @override
  void initState() {
    super.initState();
    // Generate dates: Tomorrow up to next 7 days
    _dates = List.generate(7, (index) => DateTime.now().add(Duration(days: index + 1)));
    _selectedDate = _dates.first;
    _selectedTime = _slots.first;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Book with ${widget.trainer.name}",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Date selector carousel title
          const Text(
            "Select Date",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 8),
          
          // Dates list horizontal
          SizedBox(
            height: 64,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _dates.length,
              itemBuilder: (context, index) {
                final date = _dates[index];
                final isSelected = _selectedDate != null && 
                    _selectedDate!.day == date.day && 
                    _selectedDate!.month == date.month;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDate = date;
                    });
                  },
                  child: Container(
                    width: 56,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.outlineVariant.withOpacity(0.5),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('E').format(date),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white70 : AppColors.outline,
                          ),
                        ),
                        Text(
                          "${date.day}",
                          style: TextStyle(
                            fontSize: 16,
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

          const SizedBox(height: 20),
          
          // Time Slot Title
          const Text(
            "Available Time Slots",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 8),
          
          // Slots Grid
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _slots.map((slot) {
              final isSelected = _selectedTime == slot;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedTime = slot;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.outlineVariant.withOpacity(0.5),
                    ),
                  ),
                  child: Text(
                    slot,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : AppColors.onSurface,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 32),

          CustomButton(
            text: "Confirm Booking",
            onPressed: () async {
              if (_selectedDate == null || _selectedTime == null) return;
              
              // Calculate correct booking time
              final format = DateFormat('hh:mm a');
              final time = format.parse(_selectedTime!);
              final finalDateTime = DateTime(
                _selectedDate!.year,
                _selectedDate!.month,
                _selectedDate!.day,
                time.hour,
                time.minute,
              );

              final success = await Provider.of<ScheduleProvider>(context, listen: false).bookSession(
                userId: widget.userId,
                trainerId: widget.trainer.id,
                trainerName: widget.trainer.name,
                specialty: widget.trainer.specialty,
                dateTime: finalDateTime,
              );

              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success ? "Workout session booked successfully!" : "Error booking slot."),
                    backgroundColor: success ? AppColors.secondary : AppColors.error,
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
