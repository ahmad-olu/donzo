import 'package:equatable/equatable.dart';

enum ResetPolicyType {
  manual,
  onClose,
  daily,
  weekly,
  custom,
}

class ResetPolicy extends Equatable {
  const ResetPolicy._({
    required this.type,
    this.interval,
  }) : assert(
         type != ResetPolicyType.custom || interval != null,
         'Custom reset policies require an interval.',
       );

  const ResetPolicy.manual() : this._(type: ResetPolicyType.manual);

  const ResetPolicy.onClose() : this._(type: ResetPolicyType.onClose);

  const ResetPolicy.daily() : this._(type: ResetPolicyType.daily);

  const ResetPolicy.weekly() : this._(type: ResetPolicyType.weekly);

  const ResetPolicy.custom(Duration interval)
    : this._(type: ResetPolicyType.custom, interval: interval);

  final ResetPolicyType type;
  final Duration? interval;

  bool get isCustom => type == ResetPolicyType.custom;

  @override
  List<Object?> get props => [type, interval];
}
