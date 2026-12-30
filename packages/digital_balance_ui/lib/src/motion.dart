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
  builder: (context) {
    final child = Builder(builder: builder);
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    final phone = MediaQuery.sizeOf(context).width < 600;
    return AnimatedBuilder(
      animation: animation,
      builder: (_, child) {
        final rest = 1 - Curves.easeOutCubic.transform(animation.value);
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
  },
);
