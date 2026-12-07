import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

final incrementKeySet = LogicalKeySet(LogicalKeyboardKey.arrowRight);
final decrementKeySet = LogicalKeySet(LogicalKeyboardKey.arrowLeft);

class IncrementIntent extends Intent {}

class DecrementIntent extends Intent {}

class SearchIntent extends Intent {}

class KeyboardShortcuts extends StatelessWidget {
  const KeyboardShortcuts({
    Key? key,
    required this.child,
    required this.onRightArrow,
    required this.onLeftArrow,
    required this.onTab,
  }) : super(key: key);
  final Widget child;
  final VoidCallback onRightArrow;
  final VoidCallback onLeftArrow;
  final VoidCallback onTab;

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: {
        incrementKeySet: IncrementIntent(),
        decrementKeySet: DecrementIntent(),
      },
      child: Actions(
        actions: {
          IncrementIntent: CallbackAction<IncrementIntent>(
            onInvoke: (e) => onRightArrow(),
          ),
          DecrementIntent: CallbackAction<DecrementIntent>(
            onInvoke: (e) => onLeftArrow(),
          ),
          SearchIntent: CallbackAction<SearchIntent>(
            onInvoke: (e) => onTab(),
          ),
        },
        child: child,
      ),
    );
  }
}
