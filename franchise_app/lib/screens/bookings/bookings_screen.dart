import 'package:flutter/material.dart';
import 'package:franchise_app/core/app_colors.dart';
import 'package:franchise_app/core/app_text_styles.dart';
import 'package:franchise_app/models/booking_model.dart';
import 'package:franchise_app/screens/bookings/widgets/booking_card.dart';
import 'package:franchise_app/widgets/common/dark_stat_card.dart';
import 'package:go_router/go_router.dart';

class BookingsScreen extends StatefulWidget {
  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Mock Data
  final List<Booking> _bookings = [
    Booking(
      id: 'BK-1029',
      customerName: 'Rahul Verma',
      vehicleModel: 'Tata Nexon EV',
      issueType: 'Battery Health Check',
      status: BookingStatus.diagnosis,
      technicianName: 'Amit Kumar',
      eta: '2 hrs left',
      isWarranty: true,
    ),
    Booking(
      id: 'BK-1030',
      customerName: 'Priya Sharma',
      vehicleModel: 'MG ZS EV',
      issueType: 'Software Update',
      status: BookingStatus.pending,
      technicianName: '',
      eta: 'Waiting Approval',
    ),
    Booking(
      id: 'BK-1031',
      customerName: 'Vikram Singh',
      vehicleModel: 'Hyundai Kona',
      issueType: 'Charging Port Repair',
      status: BookingStatus.repair,
      technicianName: 'Suresh',
      eta: 'tomorrow, 10 AM',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Bookings', style: AppTextStyles.heading2),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.black),
            onPressed: () {
              // TODO: Open Filter Modal
            },
          ),
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {},
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryGreen,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primaryGreen,
          isScrollable: true,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Pending'),
            Tab(text: 'In Progress'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Top Stats (Horizontal Scroll)
          Container(
            height: 125,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: const [
                DarkStatCard(
                  title: 'Total Today',
                  value: '12',
                  icon: Icons.today,
                ),
                SizedBox(width: 8),
                DarkStatCard(
                  title: 'In Progress',
                  value: '5',
                  icon: Icons.handyman,
                ),
                SizedBox(width: 8),
                DarkStatCard(
                  title: 'Completed',
                  value: '3',
                  icon: Icons.check_circle,
                ),
                SizedBox(width: 8),
                DarkStatCard(
                  title: 'Pending',
                  value: '3',
                  icon: Icons.pending_actions,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Booking List
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildBookingList(_bookings), // All
                _buildBookingList(
                  _bookings
                      .where((b) => b.status == BookingStatus.pending)
                      .toList(),
                ), // Pending
                _buildBookingList(
                  _bookings
                      .where(
                        (b) =>
                            b.status == BookingStatus.diagnosis ||
                            b.status == BookingStatus.repair,
                      )
                      .toList(),
                ), // In Progress
                _buildBookingList(
                  _bookings
                      .where((b) => b.status == BookingStatus.completed)
                      .toList(),
                ), // Completed
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: AppColors.primaryBlack,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Booking', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildBookingList(List<Booking> list) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_outlined, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text('No bookings found', style: AppTextStyles.bodyLarge),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (context, index) {
        return BookingCard(
          booking: list[index],
          onTap: () {
            context.push('/booking-details/${list[index].id}');
          },
        );
      },
    );
  }
}
