// Material and Cupertino stay on the framework libraries until apps move to
// material_ui / cupertino_ui; their types are not shared. See README.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

const Color _clear = Color(0x00000000);

/// See [AnyGlass.materialTheme].
///
/// [AnyGlass.materialTheme]: ../anyglass/AnyGlass/materialTheme.html
ThemeData anyGlassMaterialTheme(ThemeData base) {
  final clearButton = anyGlassButtonStyle();
  return base.copyWith(
    cardTheme: base.cardTheme.copyWith(
      color: _clear,
      surfaceTintColor: _clear,
      shadowColor: _clear,
      elevation: 0,
    ),
    appBarTheme: base.appBarTheme.copyWith(
      backgroundColor: _clear,
      surfaceTintColor: _clear,
      shadowColor: _clear,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    navigationBarTheme: base.navigationBarTheme.copyWith(
      backgroundColor: _clear,
      surfaceTintColor: _clear,
      shadowColor: _clear,
      elevation: 0,
    ),
    bottomNavigationBarTheme: base.bottomNavigationBarTheme.copyWith(
      backgroundColor: _clear,
      elevation: 0,
    ),
    navigationRailTheme: base.navigationRailTheme.copyWith(
      backgroundColor: _clear,
      elevation: 0,
    ),
    navigationDrawerTheme: base.navigationDrawerTheme.copyWith(
      backgroundColor: _clear,
      surfaceTintColor: _clear,
      shadowColor: _clear,
      elevation: 0,
    ),
    drawerTheme: base.drawerTheme.copyWith(
      backgroundColor: _clear,
      surfaceTintColor: _clear,
      shadowColor: _clear,
      elevation: 0,
    ),
    bottomAppBarTheme: base.bottomAppBarTheme.copyWith(
      color: _clear,
      surfaceTintColor: _clear,
      shadowColor: _clear,
      elevation: 0,
    ),
    tabBarTheme: base.tabBarTheme.copyWith(dividerColor: _clear),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: clearButton.merge(base.elevatedButtonTheme.style),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: clearButton.merge(base.filledButtonTheme.style),
    ),
    floatingActionButtonTheme: base.floatingActionButtonTheme.copyWith(
      backgroundColor: _clear,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      disabledElevation: 0,
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: _clear,
      surfaceTintColor: _clear,
      shadowColor: _clear,
      elevation: 0,
    ),
    searchBarTheme: base.searchBarTheme.copyWith(
      backgroundColor: const WidgetStatePropertyAll(_clear),
      surfaceTintColor: const WidgetStatePropertyAll(_clear),
      shadowColor: const WidgetStatePropertyAll(_clear),
      elevation: const WidgetStatePropertyAll(0),
    ),
    inputDecorationTheme: base.inputDecorationTheme.copyWith(filled: false),
  );
}

/// See [AnyGlass.buttonStyle].
///
/// [AnyGlass.buttonStyle]: ../anyglass/AnyGlass/buttonStyle.html
ButtonStyle anyGlassButtonStyle({Color? foregroundColor}) {
  return ButtonStyle(
    backgroundColor: const WidgetStatePropertyAll(_clear),
    surfaceTintColor: const WidgetStatePropertyAll(_clear),
    shadowColor: const WidgetStatePropertyAll(_clear),
    elevation: const WidgetStatePropertyAll(0),
    foregroundColor: foregroundColor == null
        ? null
        : WidgetStatePropertyAll(foregroundColor),
  );
}

/// See [AnyGlass.inputDecoration].
///
/// [AnyGlass.inputDecoration]: ../anyglass/AnyGlass/inputDecoration.html
InputDecoration anyGlassInputDecoration({
  String? hintText,
  String? labelText,
  Widget? prefixIcon,
  Widget? suffixIcon,
  EdgeInsetsGeometry contentPadding = const EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 14,
  ),
}) {
  return InputDecoration(
    hintText: hintText,
    labelText: labelText,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: false,
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    errorBorder: InputBorder.none,
    disabledBorder: InputBorder.none,
    focusedErrorBorder: InputBorder.none,
    contentPadding: contentPadding,
  );
}
