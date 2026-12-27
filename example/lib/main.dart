import 'package:flutter/foundation.dart';
// ignore: depend_on_referenced_packages
import 'package:marionette_flutter/marionette_flutter.dart';
// ignore: depend_on_referenced_packages
import 'package:marionette_material/marionette_material.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widget_library/widget_library.dart';

import 'catalog.dart';

void main() {
  if (kDebugMode) {
    MarionetteBinding.ensureInitialized(
      const MarionetteConfiguration().withMaterialUi(),
    );
  } else {
    WidgetsFlutterBinding.ensureInitialized();
  }
  runApp(CatalogApp(
    entriesBuilder: buildCatalog,
    lightTheme: ThemeData.light(useMaterial3: true),
    darkTheme: ThemeData.dark(useMaterial3: true),
  ));
}
