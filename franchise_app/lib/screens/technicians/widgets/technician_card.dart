import 'package:flutter/material.dart';
import 'package:franchise_app/core/app_colors.dart';
import 'package:franchise_app/models/technician_model.dart';

class TechnicianCard extends StatelessWidget {
  final Technician technician;
  final VoidCallback onTap;
  final VoidCallback onCall;
  final VoidCallback onChat;

  const TechnicianCard({
    super.key,
    required this.technician,
    required this.onTap,
    required this.onCall,
    required this.onChat,
  });

  Color _getStatusColor(TechnicianStatus status) {
    switch (status) {
      case TechnicianStatus.active:
        return const Color(0xFF3CD73E); // EV Green
      case TechnicianStatus.offline:
        return Colors.red;
      case TechnicianStatus.onJob:
        return const Color(0xFF2978FF); // Electric Blue
      case TechnicianStatus.onLeave:
        return Colors.orange;
    }
  }

  String _getStatusText(TechnicianStatus status) {
    switch (status) {
      case TechnicianStatus.active:
        return 'Active';
      case TechnicianStatus.offline:
        return 'Offline';
      case TechnicianStatus.onJob:
        return 'On Job';
      case TechnicianStatus.onLeave:
        return 'On Leave';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Top Section
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.grey[200],
                    child: Icon(Icons.person, color: Colors.grey[600]),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          technician.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0C1F33), // Dark Navy
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2978FF).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            technician.title,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF2978FF),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(
                        technician.status,
                      ).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _getStatusColor(
                          technician.status,
                        ).withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.circle,
                          size: 8,
                          color: _getStatusColor(technician.status),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _getStatusText(technician.status),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: _getStatusColor(technician.status),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Metrics
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildMetric('Today', '${technician.jobsToday}'),
                  Container(width: 1, height: 20, color: Colors.grey[200]),
                  _buildMetric('Active', '${technician.jobsInProgress}'),
                  Container(width: 1, height: 20, color: Colors.grey[200]),
                  _buildMetric('Done', '${technician.jobsCompleted}'),
                  Container(width: 1, height: 20, color: Colors.grey[200]),
                  Row(
                    children: [
                      Text(
                        '${technician.rating}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0C1F33),
                        ),
                      ),
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                    ],
                  ),
                ],
              ),
            ),
            // Skills
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SizedBox(
                height: 24,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: technician.skills.length,
                  separatorBuilder: (ctx, i) => const SizedBox(width: 6),
                  itemBuilder: (context, index) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F7FA), // Soft Gray
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        technician.skills[index],
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Actions
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF9FAFB),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      onPressed: onCall,
                      icon: const Icon(
                        Icons.call_outlined,
                        size: 18,
                        color: Colors.black87,
                      ),
                      label: const Text(
                        'Call',
                        style: TextStyle(color: Colors.black87, fontSize: 12),
                      ),
                    ),
                  ),
                  Container(width: 1, height: 24, color: Colors.grey[300]),
                  Expanded(
                    child: TextButton.icon(
                      onPressed: onChat,
                      icon: const Icon(
                        Icons.chat_bubble_outline,
                        size: 18,
                        color: Colors.black87,
                      ),
                      label: const Text(
                        'Chat',
                        style: TextStyle(color: Colors.black87, fontSize: 12),
                      ),
                    ),
                  ),
                  Container(width: 1, height: 24, color: Colors.grey[300]),
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () {
                        // Assign Job Logic
                      },
                      icon: const Icon(
                        Icons.assignment_ind_outlined,
                        size: 18,
                        color: Color(0xFF2978FF),
                      ),
                      label: const Text(
                        'Assign',
                        style: TextStyle(
                          color: Color(0xFF2978FF),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}
