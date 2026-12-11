/// Availability status of a single bus seat.
enum SeatStatus { available, selected, booked, bookedByMe }

/// Model representing an individual seat in the bus layout.
class SeatModel {
  const SeatModel({
    required this.number,
    required this.status,
  });

  final int number;
  final SeatStatus status;

  SeatModel copyWith({SeatStatus? status}) {
    return SeatModel(
      number: number,
      status: status ?? this.status,
    );
  }
}
