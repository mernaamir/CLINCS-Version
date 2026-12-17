import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';

/// Where one step of a new branch stands (canvas NewBranch).
enum StepStatus {
  /// Waits for the step before it.
  locked,
  todo,
  done,
}

/// The three steps before «إرسال للمراجعة» (R37): the branch's data, its
/// specialities and doctors, and each doctor's times.
final class NewBranchSteps extends Equatable {
  const NewBranchSteps({
    this.data = StepStatus.todo,
    this.doctors = StepStatus.locked,
    this.times = StepStatus.locked,
    this.specialities = 0,
    this.doctorCount = 0,
  });

  final StepStatus data;
  final StepStatus doctors;
  final StepStatus times;

  /// For «تخصصين، ٣ أطباء».
  final int specialities;
  final int doctorCount;

  /// Every step is done: the branch can go for review.
  bool get ready =>
      data == StepStatus.done &&
      doctors == StepStatus.done &&
      times == StepStatus.done;

  @override
  List<Object?> get props => [data, doctors, times, specialities, doctorCount];
}

/// The steps for a branch whose data is [dataSaved] and whose catalogue
/// is [catalogue] (null while it loads). A step opens when the one before
/// it is done: doctors need a speciality and one doctor at least, times
/// need a start for every doctor (R21, R24).
NewBranchSteps newBranchSteps({required bool dataSaved, Catalogue? catalogue}) {
  if (!dataSaved) return const NewBranchSteps();
  final specialities = catalogue?.specialities.length ?? 0;
  final doctors = catalogue?.doctors ?? const <DoctorProfile>[];
  final doctorsDone = specialities > 0 && doctors.isNotEmpty;
  final timesDone =
      doctorsDone &&
      doctors.every((d) => d.week.any((day) => day.starts.isNotEmpty));
  return NewBranchSteps(
    data: StepStatus.done,
    doctors: doctorsDone ? StepStatus.done : StepStatus.todo,
    times: !doctorsDone
        ? StepStatus.locked
        : timesDone
        ? StepStatus.done
        : StepStatus.todo,
    specialities: specialities,
    doctorCount: doctors.length,
  );
}
