import 'package:equatable/equatable.dart';
import 'clothing_item.dart';

class LaundryStatus extends Equatable {
  final String clothingItemId;
  final CleaningStatus currentStatus;
  final DateTime statusChangedDate;
  final int daysInLaundry;
  final bool isAutomatic;

  const LaundryStatus({
    required this.clothingItemId,
    required this.currentStatus,
    required this.statusChangedDate,
    required this.daysInLaundry,
    this.isAutomatic = true,
  });

  @override
  List<Object?> get props => [
        clothingItemId,
        currentStatus,
        statusChangedDate,
        daysInLaundry,
        isAutomatic,
      ];

  bool get isInLaundry => currentStatus == CleaningStatus.inLaundry;
  
  bool get shouldReturnToClean =>
      isInLaundry &&
      DateTime.now().difference(statusChangedDate).inDays >= daysInLaundry;
}
