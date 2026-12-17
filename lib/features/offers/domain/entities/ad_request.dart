import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/core/media/image_upload.dart';

/// R50: a banner, or a place in «الأكثر بحثًا».
enum AdType { banner, mostSearched }

/// R50: only the admin moves a request on.
enum AdStatus { pending, booked, declined, unknown }

typedef AdSubmission = ({
  AdType type,
  DateTime start,
  int weeks,
  String email,
  String phone,
  ImageUpload? image,
});

final class AdHistory extends Equatable {
  const AdHistory({this.requests = const [], this.incomplete = false});

  final List<AdRequest> requests;
  final bool incomplete;

  @override
  List<Object?> get props => [requests, incomplete];
}

/// A request for an ad for one branch (R50): weeks of seven days from
/// [start]. The admin books it, maybe for another period, or declines it
/// with a message.
final class AdRequest extends Equatable {
  const AdRequest({
    required this.id,
    required this.type,
    required this.start,
    required this.weeks,
    this.status = AdStatus.pending,
    this.bookedFrom,
    this.bookedTo,
    this.message,
  });

  /// R50: from 1 to 12.
  static const maxWeeks = 12;

  final String id;
  final AdType type;
  final DateTime start;
  final int weeks;
  final AdStatus status;

  /// The period the admin booked, when it differs from the one asked.
  final DateTime? bookedFrom;
  final DateTime? bookedTo;

  /// Why it was declined.
  final String? message;

  int get days => weeks * DateTime.daysPerWeek;

  /// The last day asked for.
  DateTime get end => DateTime(start.year, start.month, start.day + days - 1);

  @override
  List<Object?> get props => [
    id,
    type,
    start,
    weeks,
    status,
    bookedFrom,
    bookedTo,
    message,
  ];
}
