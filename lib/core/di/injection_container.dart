import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'injection_container.config.dart';

final GetIt getIt = GetIt.instance;

/// Wires the whole app. Call it once, before `runApp`.
@InjectableInit(preferRelativeImports: false)
Future<void> configureDependencies() async {
  await getIt.init();
}
