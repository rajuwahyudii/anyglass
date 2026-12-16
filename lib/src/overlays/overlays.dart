// Material and Cupertino stay on the framework libraries until apps move to
// material_ui / cupertino_ui; their types are not shared. See README.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../core/anyglass.dart';
import '../core/anyglass_quality.dart';

/// A dialog shell: centered glass with room for any content.
///
/// Works in Material and Cupertino apps. Use with [showAnyGlassDialog], or
/// [AnyGlassAlertDialog] for the usual title, content and actions layout.
class AnyGlassDialog extends StatelessWidget {
  /// Creates a dialog shell.
  const AnyGlassDialog({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.insetPadding = const EdgeInsets.symmetric(
      horizontal: 40,
      vertical: 24,
    ),
    this.borderRadius = const BorderRadius.all(Radius.circular(28)),
    this.maxWidth = 560,
    this.tint,
    this.tintOpacity,
    this.blur,
    this.quality = AnyGlassQuality.frosted,
    this.semanticLabel,
  });

  /// Dialog content.
  final Widget child;

  /// Space inside the glass.
  final EdgeInsetsGeometry padding;

  /// Space between the glass and the screen edges.
  final EdgeInsets insetPadding;

  /// Corner radius.
  final BorderRadiusGeometry borderRadius;

  /// Widest the dialog gets.
  final double maxWidth;

  /// See [AnyGlass.tint].
  final Color? tint;

  /// See [AnyGlass.tintOpacity]. Defaults to a little more than the theme,
  /// since dialogs are read rather than glanced at.
  final double? tintOpacity;

  /// See [AnyGlass.blur].
  final double? blur;

  /// See [AnyGlass.quality].
  final AnyGlassQuality? quality;

  /// Label read by screen readers when the dialog opens.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.viewInsetsOf(context);
    return AnimatedPadding(
      padding: insetPadding + viewInsets,
      duration: const Duration(milliseconds: 100),
      curve: Curves.decelerate,
      child: MediaQuery.removeViewInsets(
        removeLeft: true,
        removeTop: true,
        removeRight: true,
        removeBottom: true,
        context: context,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: 280, maxWidth: maxWidth),
            child: Semantics(
              scopesRoute: true,
              namesRoute: true,
              explicitChildNodes: true,
              label: semanticLabel,
              child: AnyGlass(
                borderRadius: borderRadius,
                padding: padding,
                tint: tint,
                tintOpacity: tintOpacity ?? _readableOpacity(context),
                blur: blur,
                quality: quality,
                child: Material(type: MaterialType.transparency, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

double _readableOpacity(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return dark ? 0.45 : 0.35;
}

/// The usual alert layout (title, content, actions) on glass.
class AnyGlassAlertDialog extends StatelessWidget {
  /// Creates an alert dialog.
  const AnyGlassAlertDialog({
    super.key,
    this.title,
    this.content,
    this.actions = const [],
    this.semanticLabel,
  });

  /// Title, usually a [Text].
  final Widget? title;

  /// Body, usually a [Text].
  final Widget? content;

  /// Buttons, aligned to the end.
  final List<Widget> actions;

  /// Label read by screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AnyGlassDialog(
      semanticLabel: semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            DefaultTextStyle.merge(
              style: text.headlineSmall,
              child: Semantics(header: true, child: title!),
            ),
          if (title != null && content != null) const SizedBox(height: 16),
          if (content != null)
            Flexible(
              child: SingleChildScrollView(
                child: DefaultTextStyle.merge(
                  style: text.bodyMedium,
                  child: content!,
                ),
              ),
            ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 24),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: 8,
              overflowAlignment: OverflowBarAlignment.end,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}

/// Shows a glass dialog built by [builder] and returns its result.
///
/// [builder] usually returns an [AnyGlassAlertDialog] or an
/// [AnyGlassDialog]. Works in Material and Cupertino apps; the entrance
/// animation is skipped when the platform asks to reduce motion.
Future<T?> showAnyGlassDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color barrierColor = const Color(0x33000000),
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) {
  final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  final label =
      Localizations.of<MaterialLocalizations>(
        context,
        MaterialLocalizations,
      )?.modalBarrierDismissLabel ??
      'Dismiss';
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: label,
    barrierColor: barrierColor,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    transitionDuration: reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220),
    pageBuilder: (context, _, _) => SafeArea(child: Builder(builder: builder)),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Shows a modal bottom sheet on glass and returns its result.
///
/// Needs a Material app (it uses `showModalBottomSheet`).
Future<T?> showAnyGlassBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool isDismissible = true,
  bool enableDrag = true,
  bool showDragHandle = true,
  bool useSafeArea = true,
  Color barrierColor = const Color(0x33000000),
  EdgeInsetsGeometry padding = const EdgeInsets.fromLTRB(24, 0, 24, 24),
  double radius = 28,
  AnyGlassQuality? quality = AnyGlassQuality.frosted,
  double? tintOpacity,
  RouteSettings? routeSettings,
}) {
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
  );
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    useSafeArea: useSafeArea,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: barrierColor,
    shape: shape,
    clipBehavior: Clip.antiAlias,
    routeSettings: routeSettings,
    builder: (context) {
      return AnyGlass(
        shape: shape,
        quality: quality,
        tintOpacity: tintOpacity ?? _readableOpacity(context),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showDragHandle)
                Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 36,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                )
              else
                const SizedBox(height: 24),
              Flexible(
                child: Padding(
                  padding: padding,
                  child: Builder(builder: builder),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// A floating [SnackBar] whose body is glass.
///
/// ```dart
/// ScaffoldMessenger.of(context).showSnackBar(
///   anyGlassSnackBar(content: Text('Saved')),
/// );
/// ```
SnackBar anyGlassSnackBar({
  required Widget content,
  SnackBarAction? action,
  Duration duration = const Duration(milliseconds: 4000),
  EdgeInsetsGeometry? margin,
  double? tintOpacity,
  AnyGlassQuality? quality = AnyGlassQuality.frosted,
}) {
  return SnackBar(
    behavior: SnackBarBehavior.floating,
    backgroundColor: Colors.transparent,
    elevation: 0,
    padding: EdgeInsets.zero,
    margin: margin,
    duration: duration,
    content: Builder(
      builder: (context) {
        final onSurface = Theme.of(context).colorScheme.onSurface;
        return AnyGlass(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          quality: quality,
          tintOpacity: tintOpacity ?? _readableOpacity(context),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: onSurface),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 36),
              child: Row(
                children: [
                  Expanded(child: content),
                  if (action != null)
                    TextButton(
                      onPressed: () {
                        action.onPressed();
                        ScaffoldMessenger.of(context).hideCurrentSnackBar(
                          reason: SnackBarClosedReason.action,
                        );
                      },
                      child: Text(action.label),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
