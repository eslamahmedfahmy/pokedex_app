import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:pokedex/configs/images.dart';

class PokemonRefreshControl extends StatelessWidget {
  final Future<void> Function() onRefresh;

  const PokemonRefreshControl({
    super.key,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoSliverRefreshControl(
      onRefresh: onRefresh,
      builder: (_, __, ___, ____, _____) => const Image(
        image: AppImages.pikloader,
      ),
    );
  }
}
