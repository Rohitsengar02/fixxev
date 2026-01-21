enum BookingStatus { pending, diagnosis, repair, qc, completed, cancelled }

class Booking {
  final String id;
  final String customerName;
  final String vehicleModel;
  final String issueType; // Battery, Software, etc.
  final BookingStatus status;
  final String technicianName;
  final String eta;
  final bool isWarranty;

  Booking({
    required this.id,
    required this.customerName,
    required this.vehicleModel,
    required this.issueType,
    required this.status,
    required this.technicianName,
    required this.eta,
    this.isWarranty = false,
  });
}
