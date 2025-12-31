import 'package:flutter/material.dart';
import 'package:freya_example/controllers/freya.dart';
import 'package:freya_example/widgets/freya.dart';
import 'package:provider/provider.dart';

/// Entry point for the example application.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final FreyaExampleController freyaExampleController =
      FreyaExampleController();
  await freyaExampleController.init();

  runApp(
    ChangeNotifierProvider<FreyaExampleController>.value(
      value: freyaExampleController,
      child: const MaterialApp(
        title: 'Freya Example',
        debugShowCheckedModeBanner: false,
        home: FreyaExampleWidget(),
      ),
    ),
  );
}
