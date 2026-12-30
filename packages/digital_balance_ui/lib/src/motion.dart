import 'package:material_ui/material_ui.dart';

const _duration = Duration(milliseconds: 200);

/// [showDialog] ile aynıdır; pencere telefonda alttan, geniş ekranda ortadan gelir. Sistemde
/// animasyon kapalıysa oynamaz.
Future<T?> showBalanceDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) => showDialog<T>(
  context: context,
  barrierDismissible: barrierDismissible,
  animationStyle: MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : const AnimationStyle(duration: _duration, reverseDuration: _duration),
  builder: (_) => _DialogMotion(child: Builder(builder: builder)),
);

/// Ekran boyutu değişince yalnız kendisi yeniden kurulur; pencerenin içeriği, arkasındaki sayfa
/// kapanmış olsa bile durur.
class _DialogMotion extends StatelessWidget {
  const _DialogMotion({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < 600;
    final still = MediaQuery.disableAnimationsOf(context);
    final animation = ModalRoute.of(context)!.animation!;
    return AnimatedBuilder(
      animation: animation,
      builder: (_, child) {
        final rest = still
            ? 0.0
            : 1 - Curves.easeOutCubic.transform(animation.value);
        return FractionalTranslation(
          translation: Offset(0, phone ? .06 * rest : 0),
          child: Transform.scale(
            scale: phone ? 1 : 1 - .03 * rest,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
