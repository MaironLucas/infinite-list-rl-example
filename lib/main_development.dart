import 'package:infinite_list_rl_example/app/app.dart';
import 'package:infinite_list_rl_example/bootstrap.dart';

Future<void> main() async {
  await bootstrap(() => const App());
}
