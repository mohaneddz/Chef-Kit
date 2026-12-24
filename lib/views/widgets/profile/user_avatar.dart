import 'package:chefkit/common/constants.dart';
import 'package:flutter/material.dart';

/// A round photo that falls back to a person icon when there is none.
class UserAvatar extends StatelessWidget {
  final String? url;
  final double radius;

  const UserAvatar({super.key, required this.url, required this.radius});

  @override
  Widget build(BuildContext context) {
    final source = url ?? '';
    final ImageProvider? photo = source.startsWith('http')
        ? NetworkImage(source)
        : source.startsWith('assets/')
        ? AssetImage(source)
        : null;
    return CircleAvatar(
      radius: radius,
      backgroundColor: context.brandTint,
      foregroundImage: photo,
      onForegroundImageError: photo == null ? null : (_, _) {},
      child: Icon(Icons.person, size: radius, color: context.brandText),
    );
  }
}
