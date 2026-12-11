import '../domain/care_event.dart';
import '../domain/camera_device.dart';
import '../domain/person.dart';

abstract interface class CareRepository {
  Stream<List<Person>> watchPeople();
  Stream<List<CareEvent>> watchEvents();
  Stream<List<CameraDevice>> watchCameras();
  Future<void> addPerson(Person person);
  Future<void> addCamera(CameraDevice camera);
  Future<void> updateCamera(CameraDevice camera);
  Future<void> deleteCamera(String cameraId);
  Future<void> confirmEvent(CareEvent event);
}
