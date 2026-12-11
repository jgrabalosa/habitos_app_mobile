import 'package:flutter/material.dart';

/// La hoja de Habits: la forma, el fondo y la barrita los pone el
/// `bottomSheetTheme` de la identidad. Nadie pasa `shape` ni
/// `backgroundColor` (auditoría 10-dic, T-190).
Future<T?> mostrarHojaNorday<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool arrastrable = true,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  enableDrag: arrastrable,
  showDragHandle: arrastrable,
  builder: builder,
);
