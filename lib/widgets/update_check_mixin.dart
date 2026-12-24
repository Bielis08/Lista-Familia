import 'package:material_ui/material_ui.dart';
import '../services/update_service.dart';
import 'update_dialog.dart';

/// Shared "check for updates" flow for screens that expose the update menu item.
mixin UpdateCheckMixin<T extends StatefulWidget> on State<T> {
  final UpdateService updateService = UpdateService();
  bool isCheckingUpdate = false;

  Future<void> checkForUpdate() async {
    if (isCheckingUpdate) return;
    setState(() => isCheckingUpdate = true);

    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Buscando actualizaciones...'),
        duration: Duration(seconds: 1),
      ),
    );

    final result = await updateService.checkForUpdate();

    if (!mounted) return;
    setState(() => isCheckingUpdate = false);

    switch (result.status) {
      case UpdateCheckStatus.updateAvailable:
        if (result.hasUpdate) {
          UpdateDialog.show(context, result.release!, updateService);
        } else {
          messenger.showSnackBar(
            const SnackBar(
              content: Text('No se pudo comprobar la version'),
            ),
          );
        }
      case UpdateCheckStatus.upToDate:
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Ya tienes la ultima version'),
            backgroundColor: Colors.green,
          ),
        );
      case UpdateCheckStatus.error:
        messenger.showSnackBar(
          const SnackBar(
            content: Text('No se pudo comprobar. Revisa tu conexion.'),
            backgroundColor: Colors.orange,
          ),
        );
    }
  }

  PopupMenuItem<String> buildCheckUpdateMenuItem() {
    return const PopupMenuItem<String>(
      value: 'check_update',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.system_update_outlined, size: 20),
          SizedBox(width: 10),
          Flexible(
            child: Text(
              'Buscar actualizaciones',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
