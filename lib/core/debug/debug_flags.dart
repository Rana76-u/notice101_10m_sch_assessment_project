import 'package:flutter_riverpod/flutter_riverpod.dart';

class DebugFlags {
  const DebugFlags({
    this.failNextLoad = false,
    this.failNextSave = false,
    this.returnEmpty = false,
  });

  final bool failNextLoad;
  final bool failNextSave;
  final bool returnEmpty;

  DebugFlags copyWith({
    bool? failNextLoad,
    bool? failNextSave,
    bool? returnEmpty,
  }) {
    return DebugFlags(
      failNextLoad: failNextLoad ?? this.failNextLoad,
      failNextSave: failNextSave ?? this.failNextSave,
      returnEmpty: returnEmpty ?? this.returnEmpty,
    );
  }
}

class DebugFlagsNotifier extends Notifier<DebugFlags> {
  @override
  DebugFlags build() => const DebugFlags();

  void setFailNextLoad(bool value) {
    state = state.copyWith(failNextLoad: value);
  }

  void setFailNextSave(bool value) {
    state = state.copyWith(failNextSave: value);
  }

  void setReturnEmpty(bool value) {
    state = state.copyWith(returnEmpty: value);
  }

  void clearAfterFailureLoad() {
    state = state.copyWith(failNextLoad: false);
  }

  void clearAfterFailureSave() {
    state = state.copyWith(failNextSave: false);
  }
}

final debugFlagsProvider = NotifierProvider<DebugFlagsNotifier, DebugFlags>(
  DebugFlagsNotifier.new,
);
