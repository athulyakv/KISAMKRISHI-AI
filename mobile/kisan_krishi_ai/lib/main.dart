import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/core/bootstrap.dart';
import 'src/app/kisan_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  bootstrap().then(
    (_) => runApp(
      const ProviderScope(
        child: KisanApp(),
      ),
    ),
  );
}
