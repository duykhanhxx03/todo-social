import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'theme.dart';

// ═══════════════════════════════════════════════════════════════
// Neobrutalism Card — thick border + hard shadow
// ═══════════════════════════════════════════════════════════════
class NeoCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final double borderRadius;
  final double borderWidth;
  final List<BoxShadow>? shadow;
  final EdgeInsetsGeometry? padding;
  final double rotation;

  const NeoCard({
    super.key,
    required this.child,
    this.color,
    this.borderRadius = 24,
    this.borderWidth = 4,
    this.shadow,
    this.padding,
    this.rotation = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation * 3.14159 / 180,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? AppColors.card,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: AppColors.border, width: borderWidth),
          boxShadow: shadow ?? AppShadows.medium(),
        ),
        child: child,
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Neobrutalism Button — press-down effect
// ═══════════════════════════════════════════════════════════════
class NeoButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  const NeoButton({
    super.key,
    required this.child,
    this.onTap,
    this.color,
    this.borderRadius = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
  });

  @override
  State<NeoButton> createState() => _NeoButtonState();
}

class _NeoButtonState extends State<NeoButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        transform: _pressed
            ? (Matrix4.identity()..translate(4.0, 4.0))
            : Matrix4.identity(),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.color ?? AppColors.primary,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(color: AppColors.border, width: 4),
          boxShadow: _pressed
              ? const [BoxShadow(color: Colors.transparent)]
              : AppShadows.medium(),
        ),
        child: widget.child,
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Neobrutalism Chip — pill-shaped filter tag
// ═══════════════════════════════════════════════════════════════
class NeoChip extends StatelessWidget {
  final String label;
  final PhosphorIconData? icon;
  final Color color;
  final Color textColor;
  final double rotation;
  final VoidCallback? onTap;

  const NeoChip({
    super.key,
    required this.label,
    this.icon,
    this.color = AppColors.primary,
    this.textColor = AppColors.primaryForeground,
    this.rotation = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation * 3.14159 / 180,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: AppColors.border, width: 4),
            boxShadow: AppShadows.medium(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                PhosphorIcon(icon!, size: 20),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: AppTheme.body(
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Neobrutalism Icon Button — square icon button with shadow
// ═══════════════════════════════════════════════════════════════
class NeoIconButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final double size;

  const NeoIconButton({
    super.key,
    required this.child,
    this.onTap,
    this.color,
    this.size = 48,
  });

  @override
  State<NeoIconButton> createState() => _NeoIconButtonState();
}

class _NeoIconButtonState extends State<NeoIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        transform: _pressed
            ? (Matrix4.identity()..translate(4.0, 4.0))
            : Matrix4.identity(),
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: widget.color ?? AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 4),
          boxShadow: _pressed
              ? const [BoxShadow(color: Colors.transparent)]
              : AppShadows.medium(),
        ),
        child: Center(child: widget.child),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Section Header — heading text with emoji
// ═══════════════════════════════════════════════════════════════
class SectionHeader extends StatelessWidget {
  final String title;
  final PhosphorIconData? icon;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    required this.title,
    this.icon,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 16),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text(
                  title,
                  style: AppTheme.heading(
                    fontSize: 22,
                    color: AppColors.border,
                  ),
                ),
                if (icon != null) ...[
                  const SizedBox(width: 8),
                  PhosphorIcon(icon!, size: 22, color: AppColors.border),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// App Avatar — with thick border (neobrutalism)
// ═══════════════════════════════════════════════════════════════
class AppAvatar extends StatelessWidget {
  final String? imageUrl;
  final String displayName;
  final double radius;

  const AppAvatar({
    super.key,
    this.imageUrl,
    required this.displayName,
    this.radius = 28,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border, width: 4),
        boxShadow: AppShadows.small(),
        image: imageUrl != null && imageUrl!.isNotEmpty
            ? DecorationImage(
                image: NetworkImage(imageUrl!),
                fit: BoxFit.cover,
              )
            : null,
        color: imageUrl == null || imageUrl!.isEmpty
            ? AppColors.primary.withValues(alpha: 0.2)
            : null,
      ),
      child: imageUrl == null || imageUrl!.isEmpty
          ? Center(
              child: Text(
                displayName.isNotEmpty ? displayName[0].toUpperCase() : '?',
                style: AppTheme.heading(
                  fontSize: radius * 0.7,
                  color: AppColors.primary,
                ),
              ),
            )
          : null,
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Empty State Widget
// ═══════════════════════════════════════════════════════════════
class EmptyStateWidget extends StatelessWidget {
  final PhosphorIconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(icon, size: 72, color: AppColors.mutedForeground),
            const SizedBox(height: 16),
            Text(
              title,
              style: AppTheme.heading(fontSize: 20, color: AppColors.mutedForeground),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: AppTheme.body(
                  color: AppColors.mutedForeground,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 24),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Streak Fire Widget — neobrutalism streak badge
// ═══════════════════════════════════════════════════════════════
class StreakFireWidget extends StatelessWidget {
  final int streakCount;
  final double size;

  const StreakFireWidget({
    super.key,
    required this.streakCount,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PhosphorIcon(
          PhosphorIcons.fire(PhosphorIconsStyle.fill),
          size: size * 0.7,
          color: AppColors.accent,
        ),
        Text(
          '$streakCount',
          style: AppTheme.heading(
            fontSize: size * 0.35,
            color: AppColors.accent,
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Status Badge — neo chip-style label
// ═══════════════════════════════════════════════════════════════
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final PhosphorIconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.border, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            PhosphorIcon(icon!, size: 16, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTheme.body(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Neo Text Field — input with thick border
// ═══════════════════════════════════════════════════════════════
class NeoTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final String? labelText;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const NeoTextField({
    super.key,
    this.controller,
    this.hintText,
    this.labelText,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null) ...[
          Text(labelText!, style: AppTheme.heading(fontSize: 14)),
          const SizedBox(height: 8),
        ],
        Container(
          decoration: BoxDecoration(
            color: AppColors.input,
            borderRadius: BorderRadius.circular(AppRadius.medium),
            border: Border.all(color: AppColors.border, width: 4),
            boxShadow: AppShadows.small(),
          ),
          child: TextFormField(
            controller: controller,
            obscureText: obscureText,
            maxLines: maxLines,
            keyboardType: keyboardType,
            validator: validator,
            style: AppTheme.body(fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: AppTheme.body(
                color: AppColors.mutedForeground,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              prefixIcon: prefixIcon,
              suffixIcon: suffixIcon,
            ),
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Semi-Circle Backdrop — curved header for profile
// ═══════════════════════════════════════════════════════════════
class SemiCircleBackdrop extends StatelessWidget {
  final double height;
  final Color color;
  final Widget? child;

  const SemiCircleBackdrop({
    super.key,
    this.height = 200,
    this.color = AppColors.primary,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipPath(
            clipper: _SemiCircleClipper(),
            child: Container(
              height: height,
              decoration: BoxDecoration(color: color),
            ),
          ),
          // Border line along the curve
          CustomPaint(
            size: Size(MediaQuery.of(context).size.width, height),
            painter: _SemiCircleBorderPainter(color: AppColors.border),
          ),
          if (child != null) child!,
        ],
      ),
    );
  }
}

class _SemiCircleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height * 0.65);
    path.quadraticBezierTo(
      size.width / 2,
      size.height * 1.3,
      size.width,
      size.height * 0.65,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _SemiCircleBorderPainter extends CustomPainter {
  final Color color;
  _SemiCircleBorderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    final path = Path();
    path.moveTo(0, size.height * 0.65);
    path.quadraticBezierTo(
      size.width / 2,
      size.height * 1.3,
      size.width,
      size.height * 0.65,
    );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ═══════════════════════════════════════════════════════════════
// Reaction Button — social reaction with emoji
// ═══════════════════════════════════════════════════════════════
class ReactionButton extends StatelessWidget {
  final PhosphorIconData icon;
  final String label;
  final bool selected;
  final int count;
  final VoidCallback onTap;

  const ReactionButton({
    super.key,
    required this.icon,
    required this.label,
    this.selected = false,
    this.count = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.15) : AppColors.card,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 4 : 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(icon, size: selected ? 22 : 20),
            if (count > 0) ...[
              const SizedBox(width: 6),
              Text(
                '$count',
                style: AppTheme.body(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: selected ? AppColors.primary : AppColors.foreground,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Neo App Bar — standardized top header for all screens
// ═══════════════════════════════════════════════════════════════
class NeoAppBar extends StatelessWidget {
  final String title;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? trailing;

  const NeoAppBar({
    super.key,
    required this.title,
    this.showBack = false,
    this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, MediaQuery.of(context).padding.top + 12, 16, 14),
      decoration: const BoxDecoration(
        color: AppColors.card,
        border:
            Border(bottom: BorderSide(color: AppColors.border, width: 4)),
      ),
      child: Row(
        children: [
          if (showBack) ...[
            NeoIconButton(
              size: 44,
              onTap: onBack ?? () => Navigator.of(context).pop(),
              child: PhosphorIcon(
                PhosphorIcons.arrowLeft(PhosphorIconsStyle.bold),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(title, style: AppTheme.heading(fontSize: 24)),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
