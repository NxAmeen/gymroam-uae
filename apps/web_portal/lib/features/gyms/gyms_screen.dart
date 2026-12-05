import 'package:auth_feature/auth_feature.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'gym_form.dart';
import 'providers.dart';

class GymsScreen extends ConsumerWidget {
  const GymsScreen({super.key, this.drawer});

  /// The portal menu, when shown as one of the admin sections.
  final Widget? drawer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final gyms = ref.watch(adminGymsProvider);

    Future<void> run(Future<void> Function() action) async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await action();
        ref.invalidate(adminGymsProvider);
      } catch (error) {
        messenger.showSnackBar(SnackBar(content: Text(failureText(l, error))));
      }
    }

    Future<void> edit(Gym? gym) async {
      final saved = await Navigator.of(context)
          .push<bool>(MaterialPageRoute(builder: (_) => GymForm(gym: gym)));
      if (saved == true) ref.invalidate(adminGymsProvider);
    }

    Future<void> addPhoto(Gym gym) => run(() async {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (file == null) return;
      await ref
          .read(adminGymRepositoryProvider)
          .addPhoto(
            gym.id,
            await file.readAsBytes(),
            file.name.toLowerCase().endsWith('.png') ? 'png' : 'jpg',
          );
    });

    return Scaffold(
      drawer: drawer,
      appBar: AppBar(
        title: Text('${l.portalAdmin} · ${l.gyms}'),
        actions: const [SignOutButton()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => edit(null),
        icon: const Icon(Icons.add),
        label: Text(l.addGym),
      ),
      body: ResponsiveBody(
        maxWidth: 960,
        child: gyms.when(
          loading: () => const StateView.loading(),
          error: (error, _) => StateView.error(
            error,
            onRetry: () => ref.invalidate(adminGymsProvider),
          ),
          data: (list) => list.isEmpty
              ? StateView.empty(message: l.noGymsYet)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final gym = list[i];
                    final active = gym.status == GymStatus.active;
                    final narrow =
                        MediaQuery.sizeOf(context).width < compactWidth;
                    final details = Text(
                      [
                        emirateName(l, gym.emirate),
                        tierName(l, gym.tier),
                        formatAed(gym.payoutFils ?? 0, l.localeName),
                        statusName(l, gym.status ?? GymStatus.pending),
                      ].join(' · '),
                    );
                    final actions = Wrap(
                      spacing: 8,
                      children: [
                        IconButton(
                          tooltip: l.addPhoto,
                          icon: const Icon(Icons.add_a_photo_outlined),
                          onPressed: () => addPhoto(gym),
                        ),
                        IconButton(
                          tooltip: l.editGym,
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => edit(gym),
                        ),
                        OutlinedButton(
                          onPressed: () => run(
                            () => ref
                                .read(adminGymRepositoryProvider)
                                .setStatus(
                                  gym.id,
                                  active
                                      ? GymStatus.suspended
                                      : GymStatus.active,
                                ),
                          ),
                          child: Text(active ? l.suspend : l.approve),
                        ),
                      ],
                    );
                    return Card(
                      child: ListTile(
                        title: Text(gymName(l, gym)),
                        subtitle: narrow
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [details, actions],
                              )
                            : details,
                        trailing: narrow ? null : actions,
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
