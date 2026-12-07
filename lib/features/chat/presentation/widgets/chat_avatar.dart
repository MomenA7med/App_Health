import 'package:app_health/flavor_config/app_config_utils.dart';
import 'package:app_health/local_storage/local_storage_manager.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

class ChatAvatar extends StatelessWidget {
  final String? imageUrl;
  final double size;

  const ChatAvatar({super.key, required this.imageUrl, required this.size});

  @override
  Widget build(BuildContext context) {
    final Widget placeholder = Container(
      width: size.r,
      height: size.r,
      color: AppColors.colorSecondary,
      child: Icon(
        Icons.person_outline_rounded,
        size: (size / 2).r,
        color: AppColors.colorPrimary,
      ),
    );
    final String url = _absolute(imageUrl ?? '');

    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: url.isEmpty
          ? placeholder
          : FutureBuilder<Map<String, String>>(
              future: _headers(url),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return placeholder;
                return CachedNetworkImage(
                  imageUrl: url,
                  httpHeaders: snapshot.data,
                  width: size.r,
                  height: size.r,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => placeholder,
                  errorWidget: (_, _, _) => placeholder,
                );
              },
            ),
    );
  }

  static String _absolute(String url) {
    if (url.isEmpty || url.startsWith('http')) return url;
    return '${AppConfigUtils.baseUrl}$url';
  }

  /// `/api/chat/...` files need the token; it is only sent to our server.
  static Future<Map<String, String>> _headers(String url) async {
    if (!url.startsWith('${AppConfigUtils.baseUrl}/api/chat/') ||
        !GetIt.I.isRegistered<LocalStorageManager>()) {
      return const {};
    }
    final String? token = await GetIt.I<LocalStorageManager>().getAccessToken();
    return token == null ? const {} : {'Authorization': 'Bearer $token'};
  }
}
