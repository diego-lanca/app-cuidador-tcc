import 'package:equatable/equatable.dart';
import '../domain/care_event.dart';
import '../domain/camera_device.dart';
import '../domain/person.dart';

enum CareStatus { initial, loading, ready, failure }

class CareState extends Equatable {
  const CareState({
    this.status = CareStatus.initial,
    this.people = const [],
    this.events = const [],
    this.cameras = const [],
    this.tab = 0,
    this.error = '',
  });
  final CareStatus status;
  final List<Person> people;
  final List<CareEvent> events;
  final List<CameraDevice> cameras;
  final int tab;
  final String error;
  CareState copyWith({
    CareStatus? status,
    List<Person>? people,
    List<CareEvent>? events,
    List<CameraDevice>? cameras,
    int? tab,
    String? error,
  }) => CareState(
    status: status ?? this.status,
    people: people ?? this.people,
    events: events ?? this.events,
    cameras: cameras ?? this.cameras,
    tab: tab ?? this.tab,
    error: error ?? this.error,
  );
  @override
  List<Object?> get props => [status, people, events, cameras, tab, error];
}
