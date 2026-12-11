import 'package:equatable/equatable.dart';

class CareEvent extends Equatable {
  const CareEvent({
    required this.id,
    required this.personId,
    required this.personName,
    required this.title,
    required this.detail,
    required this.time,
    required this.room,
    required this.critical,
    required this.checked,
  });
  final String id, personId, personName, title, detail, time, room;
  final bool critical, checked;
  CareEvent copyWith({bool? checked}) => CareEvent(
    id: id,
    personId: personId,
    personName: personName,
    title: title,
    detail: detail,
    time: time,
    room: room,
    critical: critical,
    checked: checked ?? this.checked,
  );
  @override
  List<Object?> get props => [
    id,
    personId,
    personName,
    title,
    detail,
    time,
    room,
    critical,
    checked,
  ];
}
