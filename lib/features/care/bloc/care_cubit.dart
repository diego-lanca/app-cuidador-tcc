import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/care_repository.dart';
import '../domain/camera_device.dart';
import '../domain/care_event.dart';
import '../domain/person.dart';
import 'care_state.dart';

class CareCubit extends Cubit<CareState> {
  CareCubit(this.repository) : super(const CareState());
  final CareRepository repository;
  StreamSubscription<List<Person>>? _peopleSubscription;
  StreamSubscription<List<CareEvent>>? _eventSubscription;
  StreamSubscription<List<CameraDevice>>? _cameraSubscription;

  void load() {
    _peopleSubscription?.cancel();
    _eventSubscription?.cancel();
    _cameraSubscription?.cancel();
    emit(state.copyWith(status: CareStatus.loading));
    _peopleSubscription = repository.watchPeople().listen((people) {
      emit(state.copyWith(status: CareStatus.ready, people: people));
      _refreshEventPeople();
    }, onError: _fail);
    _eventSubscription = repository.watchEvents().listen((events) {
      emit(state.copyWith(status: CareStatus.ready, events: events));
      _refreshEventPeople();
    }, onError: _fail);
    _cameraSubscription = repository.watchCameras().listen(
      (cameras) =>
          emit(state.copyWith(status: CareStatus.ready, cameras: cameras)),
      onError: _fail,
    );
  }

  void _refreshEventPeople() {
    final peopleById = {for (final person in state.people) person.id: person};
    final events = state.events.map((event) {
      final person = peopleById[event.personId];
      if (person == null) return event;
      return CareEvent(
        id: event.id,
        personId: event.personId,
        personName: person.name,
        title: event.title,
        detail: event.detail,
        time: event.time,
        room: event.room == 'Ambiente monitorado' ? person.room : event.room,
        critical: event.critical,
        checked: event.checked,
      );
    }).toList();
    emit(state.copyWith(events: events));
  }

  void _fail(Object error) =>
      emit(state.copyWith(status: CareStatus.failure, error: error.toString()));
  void selectTab(int index) => emit(state.copyWith(tab: index));

  Future<void> addPerson(Person person) => repository.addPerson(person);
  Future<void> addCamera(CameraDevice camera) => repository.addCamera(camera);
  Future<void> updateCamera(CameraDevice camera) =>
      repository.updateCamera(camera);
  Future<void> deleteCamera(String cameraId) =>
      repository.deleteCamera(cameraId);

  Future<void> confirmEvent(String id) async {
    final event = state.events.firstWhere((event) => event.id == id);
    await repository.confirmEvent(event);
  }

  @override
  Future<void> close() async {
    await _peopleSubscription?.cancel();
    await _eventSubscription?.cancel();
    await _cameraSubscription?.cancel();
    return super.close();
  }
}
