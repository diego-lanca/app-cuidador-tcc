import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/surface_card.dart';
import '../../auth/bloc/auth_cubit.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool alerts = false, sound = true, updatingAlerts = false;
  StreamSubscription<String>? _tokenRefresh;
  String? _savedToken;

  User? get user => context.read<AuthCubit>().currentUser;
  DocumentReference<Map<String, dynamic>>? get _profile {
    final current = user;
    return current == null
        ? null
        : FirebaseFirestore.instance.collection('usuarios').doc(current.uid);
  }

  Future<void> _setAlerts(bool enabled) async {
    if (updatingAlerts) return;
    setState(() => updatingAlerts = true);
    try {
      final profile = _profile;
      final current = user;
      if (profile == null || current == null) return;
      if (enabled) {
        final permission = await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
        if (permission.authorizationStatus == AuthorizationStatus.denied) {
          throw StateError(
            'Permissão de notificações negada nas configurações do dispositivo.',
          );
        }
        final token = await FirebaseMessaging.instance.getToken();
        if (token == null) {
          throw StateError(
            'Não foi possível obter o token de notificações neste dispositivo.',
          );
        }
        _savedToken = token;
        await profile.set({
          'fcmTokens': FieldValue.arrayUnion([token]),
        }, SetOptions(merge: true));
        await _tokenRefresh?.cancel();
        _tokenRefresh = FirebaseMessaging.instance.onTokenRefresh.listen((
          nextToken,
        ) async {
          final oldToken = _savedToken;
          if (oldToken != null) {
            await profile.update({
              'fcmTokens': FieldValue.arrayRemove([oldToken]),
            });
          }
          await profile.set({
            'fcmTokens': FieldValue.arrayUnion([nextToken]),
          }, SetOptions(merge: true));
          _savedToken = nextToken;
        });
      } else {
        final token =
            _savedToken ?? await FirebaseMessaging.instance.getToken();
        if (token != null) {
          await profile.update({
            'fcmTokens': FieldValue.arrayRemove([token]),
          });
        }
        await _tokenRefresh?.cancel();
        _tokenRefresh = null;
        _savedToken = null;
      }
      if (mounted) setState(() => alerts = enabled);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Não foi possível atualizar as notificações: $error'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => updatingAlerts = false);
    }
  }

  @override
  void dispose() {
    _tokenRefresh?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = user;
    final displayName = current?.displayName?.trim().isNotEmpty == true
        ? current!.displayName!.trim()
        : 'Cuidador Carely';
    final email = current?.email ?? '';
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Center(
          child: CircleAvatar(
            radius: 39,
            backgroundColor: const Color(0xFFE5F3F1),
            child: Text(
              displayName.isEmpty ? 'C' : displayName[0].toUpperCase(),
              style: const TextStyle(
                color: AppColors.teal,
                fontWeight: FontWeight.w800,
                fontSize: 27,
              ),
            ),
          ),
        ),
        const SizedBox(height: 11),
        Center(
          child: Text(
            displayName,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
          ),
        ),
        Center(
          child: Text(
            email,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Preferências',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: 9),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                value: alerts,
                onChanged: updatingAlerts ? null : _setAlerts,
                secondary: const Icon(
                  Icons.notifications_none,
                  color: AppColors.teal,
                ),
                title: const Text('Notificações push'),
                subtitle: Text(
                  updatingAlerts
                      ? 'Atualizando…'
                      : 'Receba avisos de eventos neste dispositivo',
                  style: const TextStyle(fontSize: 11),
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              SwitchListTile(
                value: sound,
                onChanged: (value) => setState(() => sound = value),
                secondary: const Icon(
                  Icons.volume_up_outlined,
                  color: AppColors.teal,
                ),
                title: const Text('Som nos alertas'),
                subtitle: const Text(
                  'Preferência visual do aplicativo',
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          'Conta',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: 9),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: const Icon(Icons.logout, color: AppColors.orange),
            title: const Text('Sair da conta'),
            onTap: () => context.read<AuthCubit>().signOut(),
          ),
        ),
        const SizedBox(height: 17),
        const Center(
          child: Text(
            'Carely • versão 1.0',
            style: TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ),
      ],
    );
  }
}
