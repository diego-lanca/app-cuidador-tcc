import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/person_avatar.dart';
import '../../../shared/widgets/surface_card.dart';
import '../../care/bloc/care_cubit.dart';
import '../../care/bloc/care_state.dart';
import '../../care/domain/camera_device.dart';
import '../../care/domain/person.dart';
import 'camera_setup_screen.dart';

class MonitorScreen extends StatelessWidget {
  const MonitorScreen({super.key, required this.person});
  final Person person;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Monitoramento')),
    body: BlocBuilder<CareCubit, CareState>(
      builder: (context, state) {
        final cameras = state.cameras
            .where((camera) => camera.personId == person.id)
            .toList();
        final events = state.events
            .where((event) => event.personId == person.id)
            .take(3)
            .toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 25),
          children: [
            SurfaceCard(
              child: Row(
                children: [
                  PersonAvatar(person: person, size: 52),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          person.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${person.age} anos • ${person.relation}',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Câmeras',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _openCamera(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Adicionar'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (cameras.isEmpty)
              SurfaceCard(
                child: Column(
                  children: [
                    const Icon(
                      Icons.videocam_outlined,
                      size: 38,
                      color: AppColors.teal,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Nenhuma câmera cadastrada',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Adicione uma ou mais câmeras para esta pessoa.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => _openCamera(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Cadastrar câmera'),
                    ),
                  ],
                ),
              )
            else
              ...cameras.map(
                (camera) => _CameraCard(person: person, camera: camera),
              ),
            const SizedBox(height: 18),
            const Text(
              'Eventos recentes',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 9),
            if (events.isEmpty)
              const SurfaceCard(
                child: Text(
                  'Ainda não há eventos registrados para esta pessoa.',
                  style: TextStyle(color: AppColors.muted),
                ),
              )
            else
              ...events.map(
                (event) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: SurfaceCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          event.critical
                              ? Icons.warning_amber_rounded
                              : Icons.check_circle_outline,
                          color: event.critical
                              ? AppColors.orange
                              : AppColors.teal,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                event.detail,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${event.time} • ${event.room}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 10),
            const Text(
              'As câmeras ficam vinculadas ao servidor local. A transmissão ao vivo aparece quando o serviço de vídeo estiver conectado.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                height: 1.45,
              ),
            ),
          ],
        );
      },
    ),
  );

  void _openCamera(BuildContext context, [CameraDevice? camera]) =>
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CameraSetupScreen(person: person, camera: camera),
        ),
      );
}

class _CameraCard extends StatelessWidget {
  const _CameraCard({required this.person, required this.camera});
  final Person person;
  final CameraDevice camera;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CareCubit>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SurfaceCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7F3F4),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.videocam_outlined,
                    color: AppColors.teal,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        camera.name,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        camera.room.isEmpty ? person.room : camera.room,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (action) async {
                    try {
                      if (action == 'edit') {
                        if (context.mounted) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CameraSetupScreen(
                                person: person,
                                camera: camera,
                              ),
                            ),
                          );
                        }
                      } else if (action == 'toggle') {
                        await cubit.updateCamera(
                          CameraDevice(
                            id: camera.id,
                            personId: camera.personId,
                            name: camera.name,
                            address: camera.address,
                            room: camera.room,
                            active: !camera.active,
                            status: camera.status,
                          ),
                        );
                      } else if (action == 'delete') {
                        await cubit.deleteCamera(camera.id);
                      }
                    } catch (error) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Não foi possível atualizar a câmera: $error',
                            ),
                          ),
                        );
                      }
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('Editar')),
                    PopupMenuItem(
                      value: 'toggle',
                      child: Text(camera.active ? 'Desativar' : 'Ativar'),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Remover'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 11),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F8F8),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                children: [
                  Icon(
                    camera.active
                        ? Icons.hourglass_top_rounded
                        : Icons.pause_circle_outline,
                    size: 18,
                    color: camera.active ? AppColors.teal : AppColors.muted,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      camera.active ? camera.status : 'Monitoramento pausado',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: camera.active ? AppColors.teal : AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 7),
            Text(
              camera.address,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
