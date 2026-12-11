import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/surface_card.dart';
import '../../care/bloc/care_cubit.dart';
import '../../care/domain/camera_device.dart';
import '../../care/domain/person.dart';

class CameraSetupScreen extends StatefulWidget {
  const CameraSetupScreen({super.key, required this.person, this.camera});
  final Person person;
  final CameraDevice? camera;
  @override
  State<CameraSetupScreen> createState() => _CameraSetupScreenState();
}

class _CameraSetupScreenState extends State<CameraSetupScreen> {
  late final TextEditingController name;
  late final TextEditingController address;
  late final TextEditingController room;
  bool active = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.camera?.name ?? '');
    address = TextEditingController(text: widget.camera?.address ?? '');
    room = TextEditingController(
      text: widget.camera?.room ?? widget.person.room,
    );
    active = widget.camera?.active ?? true;
  }

  @override
  void dispose() {
    name.dispose();
    address.dispose();
    room.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final source = Uri.tryParse(address.text.trim());
    if (name.text.trim().isEmpty ||
        source?.scheme != 'rtsp' ||
        (source?.host.isEmpty ?? true)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe um nome e um endereço RTSP válido.'),
        ),
      );
      return;
    }
    if (source!.userInfo.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não inclua usuário ou senha no endereço. Configure essas credenciais no servidor local.',
          ),
        ),
      );
      return;
    }
    setState(() => saving = true);
    final camera = CameraDevice(
      id: widget.camera?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      personId: widget.person.id,
      name: name.text.trim(),
      address: address.text.trim(),
      room: room.text.trim(),
      active: active,
    );
    try {
      if (widget.camera == null) {
        await context.read<CareCubit>().addCamera(camera);
      } else {
        await context.read<CareCubit>().updateCamera(camera);
      }
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível salvar a câmera: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.camera == null ? 'Adicionar câmera' : 'Editar câmera'),
    ),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        SurfaceCard(
          child: Row(
            children: [
              const Icon(Icons.videocam_outlined, color: AppColors.teal),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Acompanhando ${widget.person.name}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Identificação',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: name,
          maxLength: 50,
          decoration: const InputDecoration(
            labelText: 'Nome da câmera',
            hintText: 'Ex.: Quarto da Maria',
            prefixIcon: Icon(Icons.label_outline),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: room,
          decoration: const InputDecoration(
            labelText: 'Ambiente',
            hintText: 'Quarto',
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Conexão RTSP',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: address,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'Endereço da câmera',
            hintText: 'rtsp://192.168.0.20:554/stream',
            prefixIcon: Icon(Icons.link),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Informe o endereço sem usuário ou senha. As credenciais da câmera ficam no servidor local; o app não grava senhas no Firestore.',
          style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.5),
        ),
        const SizedBox(height: 14),
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          value: active,
          onChanged: (value) => setState(() => active = value),
          title: const Text('Câmera ativa'),
          subtitle: const Text(
            'O servidor pode usar esta câmera para monitoramento',
            style: TextStyle(fontSize: 11),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 50,
          child: FilledButton(
            onPressed: saving ? null : save,
            child: saving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    widget.camera == null
                        ? 'Salvar câmera'
                        : 'Salvar alterações',
                  ),
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          'O cadastro no Firebase fica disponível imediatamente. O teste RTSP e o vídeo dependem do serviço do servidor local.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, fontSize: 11, height: 1.45),
        ),
      ],
    ),
  );
}
