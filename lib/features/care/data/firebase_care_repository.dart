import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../domain/camera_device.dart';
import '../domain/care_event.dart';
import '../domain/person.dart';
import 'care_repository.dart';

class FirebaseCareRepository implements CareRepository {
  FirebaseCareRepository(this.db, this.auth);
  final FirebaseFirestore db;
  final FirebaseAuth auth;

  String get _uid =>
      auth.currentUser?.uid ??
      (throw StateError('Entre na sua conta para continuar.'));
  Query<Map<String, dynamic>> get _people => db
      .collection('pessoas_monitoradas')
      .where('cuidadorUid', isEqualTo: _uid);
  Query<Map<String, dynamic>> get _events =>
      db.collection('eventos').where('cuidadorUid', isEqualTo: _uid);
  Query<Map<String, dynamic>> get _cameras =>
      db.collection('cameras').where('cuidadorUid', isEqualTo: _uid);

  @override
  Stream<List<Person>> watchPeople() => _people.snapshots().map(
    (snapshot) => snapshot.docs.map((doc) {
      final data = doc.data();
      return Person(
        id: doc.id,
        name: (data['nome'] ?? data['name'] ?? '') as String,
        age: _age(data),
        relation:
            (data['relacao'] ?? data['parentesco'] ?? 'Familiar') as String,
        room: (data['ambiente'] ?? data['localizacao'] ?? '') as String,
        status:
            (data['statusMonitoramento'] ??
                    data['status'] ??
                    'Aguardando câmera')
                as String,
        attention: (data['atencao'] ?? false) as bool,
      );
    }).toList(),
  );

  @override
  Stream<List<CareEvent>> watchEvents() => _events.snapshots().map((snapshot) {
    final docs = snapshot.docs.toList()
      ..sort((a, b) => _dateOf(b.data()).compareTo(_dateOf(a.data())));
    return docs.map((doc) {
      final data = doc.data();
      final type = (data['tipo'] ?? data['titulo'] ?? 'Evento') as String;
      final status = (data['status'] ?? '') as String;
      final checked = data['verificado'] == true || status == 'verificado';
      return CareEvent(
        id: doc.id,
        personId: (data['pessoaId'] ?? data['pessoa_id'] ?? '') as String,
        personName:
            (data['pessoaNome'] ?? data['pessoa_nome'] ?? 'Pessoa monitorada')
                as String,
        title: _eventTitle(type),
        detail: (data['descricao'] ?? _eventDescription(type)) as String,
        time: _formatDate(
          data['dataHora'] ?? data['criado_em'] ?? data['horario'],
        ),
        room:
            (data['local'] ?? data['ambiente'] ?? 'Ambiente monitorado')
                as String,
        critical: type != 'movimento_normal',
        checked: checked,
      );
    }).toList();
  });

  @override
  Stream<List<CameraDevice>> watchCameras() => _cameras.snapshots().map(
    (snapshot) => snapshot.docs.map((doc) {
      final data = doc.data();
      return CameraDevice(
        id: doc.id,
        personId: (data['pessoaId'] ?? data['pessoa_id'] ?? '') as String,
        name: (data['nome'] ?? 'Câmera') as String,
        address: (data['enderecoRtsp'] ?? data['endereco'] ?? '') as String,
        room: (data['ambiente'] ?? '') as String,
        active: (data['ativa'] ?? false) as bool,
        status: (data['statusConexao'] ?? 'Aguardando servidor') as String,
      );
    }).toList(),
  );

  @override
  Future<void> addPerson(Person person) =>
      db.collection('pessoas_monitoradas').add({
        'cuidadorUid': _uid,
        'nome': person.name,
        'idade': person.age,
        'relacao': person.relation,
        'ambiente': person.room,
        'statusMonitoramento': 'Aguardando câmera',
        'atencao': false,
        'criadoEm': FieldValue.serverTimestamp(),
      });

  @override
  Future<void> addCamera(CameraDevice camera) =>
      db.collection('cameras').doc(camera.id).set({
        'cuidadorUid': _uid,
        'pessoaId': camera.personId,
        'nome': camera.name,
        'enderecoRtsp': camera.address,
        'ambiente': camera.room,
        'ativa': camera.active,
        'statusConexao': 'Aguardando servidor',
        'criadoEm': FieldValue.serverTimestamp(),
      });

  @override
  Future<void> updateCamera(CameraDevice camera) =>
      db.collection('cameras').doc(camera.id).update({
        'nome': camera.name,
        'enderecoRtsp': camera.address,
        'ambiente': camera.room,
        'ativa': camera.active,
      });

  @override
  Future<void> deleteCamera(String cameraId) =>
      db.collection('cameras').doc(cameraId).delete();

  @override
  Future<void> confirmEvent(CareEvent event) =>
      db.collection('eventos').doc(event.id).update({
        'status': 'verificado',
        'verificado': true,
        'verificadoEm': FieldValue.serverTimestamp(),
        'verificadoPor': _uid,
      });

  int _age(Map<String, dynamic> data) {
    if (data['idade'] is int) return data['idade'] as int;
    final birth = data['dataNascimento'];
    if (birth is Timestamp) {
      final date = birth.toDate();
      final now = DateTime.now();
      return now.year -
          date.year -
          ((now.month < date.month ||
                  (now.month == date.month && now.day < date.day))
              ? 1
              : 0);
    }
    return 0;
  }

  DateTime _dateOf(Map<String, dynamic> data) {
    final value = data['dataHora'] ?? data['criadoEm'] ?? data['criado_em'];
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) {
      return DateTime.tryParse(value)?.toLocal() ?? DateTime(1970);
    }
    return DateTime(1970);
  }

  String _formatDate(dynamic value) {
    DateTime? date;
    if (value is Timestamp) date = value.toDate();
    if (value is DateTime) date = value;
    if (value is String) date = DateTime.tryParse(value)?.toLocal();
    if (date == null) return value?.toString() ?? 'Horário indisponível';
    final now = DateTime.now();
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return date.year == now.year &&
            date.month == now.month &&
            date.day == now.day
        ? 'Hoje, $hour:$minute'
        : '$day/$month/${date.year} • $hour:$minute';
  }

  String _eventTitle(String type) => switch (type) {
    'queda' || 'fall' => 'Possível queda',
    'imobilidade' || 'ausencia_movimento' => 'Ausência de movimento',
    'saida_area_segura' => 'Saída da área segura',
    'movimento_normal' => 'Movimento normal',
    _ => type.replaceAll('_', ' '),
  };

  String _eventDescription(String type) => switch (type) {
    'queda' || 'fall' =>
      'O sistema de monitoramento registrou uma possível queda. Verifique a situação da pessoa.',
    'imobilidade' || 'ausencia_movimento' =>
      'Foi detectado um período prolongado sem movimento.',
    'saida_area_segura' =>
      'A pessoa monitorada pode ter saído da área acompanhada.',
    _ => 'Ocorrência registrada pelo sistema de monitoramento.',
  };
}
