import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'motion.dart';

/// زر رئيسي على شكل كبسولة بتدرّج ذهبي (يُستخدم لإجراءات مثل "التالي"،
/// "إضافة اللاعب"، "إنشاء بطولة").
class GradientActionButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final Gradient gradient;
  final Color textColor;

  const GradientActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
    this.gradient = AppTheme.goldGradient,
    this.textColor = const Color(0xFF16130A),
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    final child = Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        gradient: disabled ? null : gradient,
        color: disabled ? (AppTheme.isDark(context) ? AppTheme.surfaceDarkAlt : const Color(0xFFE3E6EE)) : null,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        boxShadow: disabled
            ? null
            : [
                BoxShadow(
                  color: (gradient.colors.first).withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              color: disabled ? AppTheme.textMutedOnBg(context) : textColor,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          if (icon != null) ...[
            const SizedBox(width: 10),
            Icon(icon, color: disabled ? AppTheme.textMutedOnBg(context) : textColor, size: 20),
          ],
        ],
      ),
    );

    final button = PressableScale(
      onTap: onPressed,
      child: Material(color: Colors.transparent, child: child),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// زر ثانوي بحدود فقط (يُستخدم لإجراءات مثل "السابق"، "إلغاء").
class OutlinePillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;

  const OutlinePillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = AppTheme.accentBlue,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: color.withValues(alpha: 0.55)),
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
            Text(label),
          ],
        ),
      ),
    );
  }
}

/// بطاقة عامة بحدود متوهّجة، تُستخدم كإطار موحّد لكل الصناديق في التطبيق.
class GlowCard extends StatelessWidget {
  final Widget child;
  final Color borderColor;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool glow;

  const GlowCard({
    super.key,
    required this.child,
    this.borderColor = AppTheme.accentBlue,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.onLongPress,
    this.glow = false,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      decoration: AppTheme.cardDecoration(context, borderColor: borderColor, glow: glow),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
    return card;
  }
}

/// وصف حالة خطوة واحدة في مؤشّر المعالج (Wizard).
enum WizardStepState { upcoming, current, done }

class WizardStepData {
  final String label;
  final WizardStepState state;
  const WizardStepData({required this.label, required this.state});
}

/// مؤشّر خطوات أفقي بنمط eFootball: دوائر مرقّمة/بعلامة صح متصلة بخط،
/// مع تلوين حسب الحالة (قادمة/حالية/منتهية).
class WizardStepIndicator extends StatelessWidget {
  final List<WizardStepData> steps;
  final ValueChanged<int>? onStepTap;

  const WizardStepIndicator({super.key, required this.steps, this.onStepTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: AppTheme.cardDecoration(
        context,
        borderColor: AppTheme.accentBlue,
        opacity: 0.3,
        radius: AppTheme.radiusMd,
      ),
      child: Row(
        children: [
          for (int i = 0; i < steps.length; i++) ...[
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onStepTap == null ? null : () => onStepTap!(i),
                child: _StepCircle(index: i + 1, data: steps[i]),
              ),
            ),
            if (i != steps.length - 1)
              Expanded(
                child: Container(
                  height: 1.4,
                  margin: const EdgeInsets.only(bottom: 22),
                  color: (steps[i].state == WizardStepState.done
                          ? AppTheme.accentGreen
                          : AppTheme.textMutedOnBg(context))
                      .withValues(alpha: 0.5),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _StepCircle extends StatelessWidget {
  final int index;
  final WizardStepData data;
  const _StepCircle({required this.index, required this.data});

  @override
  Widget build(BuildContext context) {
    Color circleColor;
    Widget inner;
    switch (data.state) {
      case WizardStepState.done:
        circleColor = AppTheme.accentGreen;
        inner = const Icon(Icons.check, color: Colors.white, size: 16);
        break;
      case WizardStepState.current:
        circleColor = AppTheme.accentBlue;
        inner = Text('$index', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800));
        break;
      case WizardStepState.upcoming:
        circleColor = Colors.transparent;
        inner = Text('$index', style: TextStyle(color: AppTheme.textMutedOnBg(context), fontWeight: FontWeight.w700));
        break;
    }

    final circle = Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: circleColor,
        border: data.state == WizardStepState.upcoming
            ? Border.all(color: AppTheme.textMutedOnBg(context).withValues(alpha: 0.6))
            : null,
        boxShadow: data.state == WizardStepState.current
            ? [BoxShadow(color: AppTheme.accentBlue.withValues(alpha: 0.55), blurRadius: 10, spreadRadius: 1)]
            : null,
      ),
      alignment: Alignment.center,
      child: inner,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        data.state == WizardStepState.current
            ? PulseGlow(minScale: 1.0, maxScale: 1.12, duration: const Duration(milliseconds: 1400), child: circle)
            : circle,
        const SizedBox(height: 6),
        Text(
          data.label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: data.state == WizardStepState.current ? FontWeight.w800 : FontWeight.w500,
            color: data.state == WizardStepState.current ? AppTheme.textOnBg(context) : AppTheme.textMutedOnBg(context),
          ),
        ),
      ],
    );
  }
}

/// حاوية دائرية بإطار متوهّج (تُستخدم لشعار البطولة/شعار اللاعب في المعالج).
class GlowAvatarPlaceholder extends StatelessWidget {
  final double size;
  final Widget child;
  final Color color;
  const GlowAvatarPlaceholder({
    super.key,
    required this.child,
    this.size = 96,
    this.color = AppTheme.accentBlue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color.withValues(alpha: 0.35), Colors.transparent]),
        border: Border.all(color: color, width: 2),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 18, spreadRadius: 1)],
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

/// شارة صغيرة بحبّة ملوّنة لعرض حالة (مثال: 🟢 جارية) — تُستخدم بدل النصوص
/// المجرّدة لإعطاء إحساس بصري أسرع عن الحالة.
class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  const StatusPill({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 7, height: 7, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

/// صفّ معلومة بأيقونة + تسمية + قيمة، بنفس نمط "عدد اللاعبين 16" في تصميم
/// eFootball المرجعي.
class InfoStatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  const InfoStatRow({super.key, required this.icon, required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.textMutedOnBg(context)),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: TextStyle(color: AppTheme.textMutedOnBg(context), fontSize: 13.5))),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: valueColor ?? AppTheme.textOnBg(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// حالة فارغة موحّدة (أيقونة متوهّجة نابضة + عنوان + وصف + زرّ إجراء رئيسي
/// واختياريًا زرّ ثانوي) — بنفس روح شاشة "لا توجد بطولات جارية بعد" المرجعية.
class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final Color color;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.color = AppTheme.accentBlue,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PulseGlow(
              minScale: 0.98,
              maxScale: 1.04,
              child: GlowAvatarPlaceholder(
                size: 120,
                color: color,
                child: Icon(icon, size: 52, color: color),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textOnBg(context)),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textMutedOnBg(context), fontSize: 13.5),
            ),
            const SizedBox(height: 24),
            GradientActionButton(label: primaryLabel, icon: Icons.add, onPressed: onPrimary, expand: false),
            if (secondaryLabel != null) ...[
              const SizedBox(height: 12),
              OutlinePillButton(label: secondaryLabel!, icon: Icons.add, onPressed: onSecondary),
            ],
          ],
        ),
      ),
    );
  }
}

/// شريط تنقل سفلي مخصّص بصندوق مذهَّب الحدود حول العنصر النشط — بنفس نمط
/// الشريط السفلي في الصورة المرجعية بدل مؤشّر NavigationBar الافتراضي.
class GameBottomNavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  const GameBottomNavItem({required this.icon, required this.selectedIcon, required this.label});
}

class GameBottomNavBar extends StatelessWidget {
  final List<GameBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const GameBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.navBg(context),
        border: Border(top: BorderSide(color: AppTheme.accentBlue.withValues(alpha: 0.18))),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              for (int i = 0; i < items.length; i++)
                Expanded(child: _NavItem(item: items[i], selected: i == currentIndex, onTap: () => onTap(i))),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final GameBottomNavItem item;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem({required this.item, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.accentGold.withValues(alpha: 0.10) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(
            color: selected ? AppTheme.accentGold.withValues(alpha: 0.55) : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(selected ? item.selectedIcon : item.icon, size: 22, color: selected ? AppTheme.accentGold : AppTheme.textMutedOnBg(context)),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: selected ? AppTheme.accentGold : AppTheme.textMutedOnBg(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
