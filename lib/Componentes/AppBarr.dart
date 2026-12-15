import 'package:flutter/material.dart';

class CustomGreetingAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String userName;
  final String subtitle;
  final String avatarUrl;
  final bool hasUnreadNotifications;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onAddTap;

  const CustomGreetingAppBar({
    super.key,
    required this.userName,
    required this.subtitle,
    required this.avatarUrl,
    this.hasUnreadNotifications = true,
    this.onAvatarTap,
    this.onNotificationTap,
    this.onAddTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(80);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black, // Fundo escuro esverdeado da imagem
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              // Avatar circular
              GestureDetector(
                onTap: onAvatarTap,
                child: CircleAvatar(
                  radius: 25,
                  backgroundColor: const Color(0xFF1F2421),
                  backgroundImage: avatarUrl.isEmpty ? null : NetworkImage(avatarUrl),
                  onBackgroundImageError: avatarUrl.isEmpty ? null : (_, __) {},
                  child: avatarUrl.isEmpty
                      ? const Icon(Icons.person, color: Colors.white70)
                      : null,
                ),
              ),
              const SizedBox(width: 12),

              // Saudação + Subtítulo
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Olá, $userName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFF3F5F2),
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        height: 1.15,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF9EA59C),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),

              // Botão de notificação com ponto vermelho
              _CircleActionButton(
                size: 48,
                backgroundColor: const Color(0xFF151814),
                onTap: onNotificationTap,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(
                      Icons.notifications_none_rounded,
                      color: Color(0xFFD6DBD4),
                      size: 24,
                    ),
                    if (hasUnreadNotifications)
                      Positioned(
                        top: 1,
                        right: 1,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFF3B30),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),

              // Botão circular verde brilhante "+"
              _CircleActionButton(
                size: 50,
                backgroundColor: const Color(0xFF47F500),
                onTap: onAddTap,
                child: const Icon(
                  Icons.add,
                  color: Color(0xFF0A1404),
                  size: 26,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  final double size;
  final Color backgroundColor;
  final VoidCallback? onTap;
  final Widget child;

  const _CircleActionButton({
    required this.size,
    required this.backgroundColor,
    required this.child,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Center(child: child),
        ),
      ),
    );
  }
}