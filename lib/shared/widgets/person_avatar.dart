import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../features/care/domain/person.dart';

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, required this.person, this.size = 46});
  final Person person;
  final double size;
  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: const Color(0xFFE6F6F2),
    child: Text(
      person.initials,
      style: TextStyle(
        color: AppColors.teal,
        fontWeight: FontWeight.w800,
        fontSize: size * .3,
      ),
    ),
  );
}
