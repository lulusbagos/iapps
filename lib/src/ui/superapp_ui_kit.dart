import 'package:flutter/material.dart';

class SuperappCommandHeader extends StatelessWidget {
  const SuperappCommandHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.color,
  });

  final String title;
  final String subtitle;
  final String badge;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: color.withValues(alpha: 0.18),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 5),
                Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Chip(label: Text(badge)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SuperappMetricCard extends StatelessWidget {
  const SuperappMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.caption,
    required this.color,
  });

  final String label;
  final String value;
  final String caption;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(Icons.bolt_outlined, color: color),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(caption, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SuperappRoleBadge extends StatelessWidget {
  const SuperappRoleBadge({
    super.key,
    required this.label,
    required this.level,
    required this.color,
  });

  final String label;
  final int level;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Permission level $level',
      child: Chip(
        backgroundColor: color.withValues(alpha: 0.18),
        label: Text(label, overflow: TextOverflow.ellipsis),
        avatar: const Icon(Icons.verified_user_outlined, size: 16),
      ),
    );
  }
}

class SuperappSectionTitle extends StatelessWidget {
  const SuperappSectionTitle({super.key, required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        if (trailing != null) Text(trailing!),
      ],
    );
  }
}

class SuperappAccessNotice extends StatelessWidget {
  const SuperappAccessNotice({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
