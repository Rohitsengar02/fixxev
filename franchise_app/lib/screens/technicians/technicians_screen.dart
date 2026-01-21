import 'package:flutter/material.dart';
import 'package:franchise_app/core/app_colors.dart';
import 'package:franchise_app/core/app_text_styles.dart';
import 'package:franchise_app/models/technician_model.dart';
import 'package:franchise_app/screens/technicians/widgets/technician_card.dart';
import 'package:franchise_app/widgets/common/dark_stat_card.dart';
import 'package:go_router/go_router.dart';

class TechniciansScreen extends StatefulWidget {
  const TechniciansScreen({super.key});

  @override
  State<TechniciansScreen> createState() => _TechniciansScreenState();
}

class _TechniciansScreenState extends State<TechniciansScreen> {
  // Mock Data
  final List<Technician> _technicians = [
    Technician(
      id: 'T-001',
      name: 'Amit Kumar',
      title: 'Senior Technician',
      rating: 4.8,
      experienceYears: 5,
      jobsToday: 4,
      jobsInProgress: 1,
      jobsCompleted: 3,
      status: TechnicianStatus.active,
      skills: ['Battery Module', 'Software Diagnostics', 'HV Systems'],
    ),
    Technician(
      id: 'T-002',
      name: 'Sunil Singh',
      title: 'Junior Mechanic',
      rating: 4.2,
      experienceYears: 2,
      jobsToday: 2,
      jobsInProgress: 2,
      jobsCompleted: 0,
      status: TechnicianStatus.onJob,
      skills: ['General Repair', 'Tire Change', 'Brakes'],
    ),
    Technician(
      id: 'T-003',
      name: 'Rahul Sharma',
      title: 'EV Specialist',
      rating: 4.9,
      experienceYears: 6,
      jobsToday: 0,
      jobsInProgress: 0,
      jobsCompleted: 0,
      status: TechnicianStatus.offline,
      skills: ['Advanced Diagnostics', 'Motor Repair', 'Sensors'],
    ),
    Technician(
      id: 'T-004',
      name: 'Vikram Patel',
      title: 'Field Technician',
      rating: 4.5,
      experienceYears: 3,
      jobsToday: 0,
      jobsInProgress: 0,
      jobsCompleted: 0,
      status: TechnicianStatus.onLeave,
      skills: ['Pickup & Drop', 'Basic Checkup'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground, // Or Soft Gray #F5F7FA
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Technicians', style: AppTextStyles.heading2),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.black),
            onPressed: () {
              // Filter Modal
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.add_circle_outline,
              color: AppColors.primaryGreen,
            ),
            onPressed: () {
              // Add Technician
              context.push('/add-technician');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Top Stats Bar
          Container(
            height: 125,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: const [
                DarkStatCard(
                  title: 'Total Techs',
                  value: '12',
                  icon: Icons.group,
                ),
                SizedBox(width: 8),
                DarkStatCard(
                  title: 'Active Now',
                  value: '8',
                  icon: Icons.person_pin_circle,
                  subtext: 'ONLINE',
                ),
                SizedBox(width: 8),
                DarkStatCard(
                  title: 'On Jobs',
                  value: '5',
                  icon: Icons.build_circle,
                ),
                SizedBox(width: 8),
                DarkStatCard(
                  title: 'Offline',
                  value: '2',
                  icon: Icons.person_off,
                ),
                SizedBox(width: 8),
                DarkStatCard(
                  title: 'On Leave',
                  value: '1',
                  icon: Icons.beach_access,
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _technicians.length,
              itemBuilder: (context, index) {
                return TechnicianCard(
                  technician: _technicians[index],
                  onTap: () {
                    context.push(
                      '/technician-details/${_technicians[index].id}',
                    );
                  },
                  onCall: () {},
                  onChat: () {},
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
