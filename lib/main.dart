import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
 
import 'app.dart';
import 'core/di/injection_container.dart';
import 'core/localization/locale_cubit.dart';
import 'features/books/presentation/cubit/search_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<LocaleCubit>(create: (context) => getIt<LocaleCubit>()),
        BlocProvider<SearchCubit>(
          create: (context) => getIt<SearchCubit>()..restoreLastSearch(),
        ),
      ],
      child: const BookExplorerApp(),
    ),
  );
}
