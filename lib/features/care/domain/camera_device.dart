import 'package:equatable/equatable.dart';

class CameraDevice extends Equatable {
  const CameraDevice({
    required this.id,
    required this.personId,
    required this.name,
    required this.address,
    required this.room,
    required this.active,
    this.status = 'Aguardando servidor',
  });
  final String id, personId, name, address, room, status;
  final bool active;
  @override
  List<Object?> get props => [
    id,
    personId,
    name,
    address,
    room,
    active,
    status,
  ];
}
