/// Controllers a screen shares with everything opened from it, kept while at
/// least one copy of that screen is open and removed with the last one.
///
/// Route-bound GetX controllers did not survive a second Home: opened again
/// from a notification, GetX closed the new copies instead of the old ones,
/// so the chat stopped updating and its text box was unusable. [put] must
/// register them as `permanent`, [remove] must delete them with `force`.
///
/// Write the type, `Get.put<XController>(...)`: as `() => Get.put(X())` it is
/// registered under `void` and never found.
class SharedControllers {
  SharedControllers({required this.put, required this.remove});

  final void Function() put;
  final void Function() remove;
  int _screens = 0;

  /// Call in `initState`.
  void attach() {
    _screens++;
    put();
  }

  /// Call in `dispose`.
  void detach() {
    _screens--;
    if (_screens == 0) remove();
  }
}
