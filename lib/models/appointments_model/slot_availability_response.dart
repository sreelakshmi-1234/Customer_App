class SlotAvailabilityResponse {
  final bool? success;
  final List<SlotDateAvailability> availability;

  const SlotAvailabilityResponse({this.success, this.availability = const []});

  factory SlotAvailabilityResponse.fromJson(Map<String, dynamic> json) {
    final availability = json['availability'];
    return SlotAvailabilityResponse(
      success: json['success'] as bool?,
      availability: availability is List
          ? availability
                .whereType<Map<String, dynamic>>()
                .map(SlotDateAvailability.fromJson)
                .toList()
          : const [],
    );
  }
}

class SlotDateAvailability {
  final String date;
  final String status;
  final int availableSlots;

  const SlotDateAvailability({
    required this.date,
    required this.status,
    required this.availableSlots,
  });

  factory SlotDateAvailability.fromJson(Map<String, dynamic> json) {
    return SlotDateAvailability(
      date: json['date'] as String,
      status: json['status'] as String,
      availableSlots: json['available_slots'] as int? ?? 0,
    );
  }
}
