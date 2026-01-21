import 'package:flutter/material.dart';
import 'package:franchise_app/core/app_colors.dart';
import 'package:franchise_app/core/app_text_styles.dart';
import 'package:franchise_app/models/booking_model.dart';
import 'package:go_router/go_router.dart';

class BookingDetailsScreen extends StatelessWidget {
  final String bookingId;

  const BookingDetailsScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    // Mock Data Fetch based on ID
    final booking = Booking(
      id: bookingId,
      customerName: 'Rahul Verma',
      vehicleModel: 'Tata Nexon EV',
      issueType: 'Battery Health Check',
      status: BookingStatus.diagnosis,
      technicianName: 'Amit Kumar',
      eta: '2 hrs left',
      isWarranty: true,
    );

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: Text('Booking #$bookingId'),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text(
              'Edit',
              style: TextStyle(
                color: AppColors.primaryGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Dark Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1C1C1E), Color(0xFF000000)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.vehicleModel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            booking.id,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          booking.status.name.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildHeaderStart('ETA', booking.eta),
                      Container(height: 30, width: 1, color: Colors.white24),
                      _buildHeaderStart('Technician', booking.technicianName),
                      Container(height: 30, width: 1, color: Colors.white24),
                      _buildHeaderStart(
                        'Type',
                        booking.isWarranty ? 'Warranty' : 'Paid',
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Tabs / Sections
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Customer Details'),
                  _buildInfoCard([
                    _buildDetailRow(Icons.person, 'Name', booking.customerName),
                    _buildDetailRow(Icons.phone, 'Mobile', '+91 98765 43210'),
                    _buildDetailRow(
                      Icons.location_on,
                      'Address',
                      'Sector 18, Noida',
                    ),
                  ]),

                  const SizedBox(height: 20),
                  _buildSectionTitle('Issue Description'),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.inputBorder),
                    ),
                    child: Text(
                      'Customer reported reduced range and slow charging times. Needs comprehensive battery diagnostic scan.',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),

                  const SizedBox(height: 20),
                  _buildSectionTitle('Workflow Timeline'),
                  _buildTimelineItem('Booking Created', '10:00 AM', true, true),
                  _buildTimelineItem(
                    'Vehicle Received',
                    '10:30 AM',
                    true,
                    true,
                  ),
                  _buildTimelineItem(
                    'Diagnosis Started',
                    '11:00 AM',
                    true,
                    true,
                  ),
                  _buildTimelineItem(
                    'Estimate Approval',
                    'Pending',
                    false,
                    false,
                  ),
                  _buildTimelineItem('Repair', 'Pending', false, false),

                  const SizedBox(height: 30),
                  // Actions
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(color: Colors.red),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Reject / Cancel',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Update Status',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(title, style: AppTextStyles.heading2.copyWith(fontSize: 16)),
    );
  }

  Widget _buildHeaderStart(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 10),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(color: Colors.grey)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
    String title,
    String time,
    bool isCompleted,
    bool isCurrent,
  ) {
    return Row(
      children: [
        Column(
          children: [
            Container(
              height: 10,
              width: 2,
              color: isCompleted ? AppColors.primaryGreen : Colors.grey[200],
            ),
            Icon(
              isCompleted
                  ? Icons.check_circle
                  : (isCurrent
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked),
              color: isCompleted
                  ? AppColors.primaryGreen
                  : (isCurrent ? AppColors.primaryBlack : Colors.grey[300]),
              size: 20,
            ),
            Container(
              height: 30,
              width: 2,
              color: isCompleted ? AppColors.primaryGreen : Colors.grey[200],
            ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: isCurrent || isCompleted
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: isCompleted || isCurrent ? Colors.black : Colors.grey,
                ),
              ),
              Text(
                time,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
