import 'dart:js_interop';

@JS('navigator.locks')
external _Locks? get _locks;

extension type _Locks(JSObject _) implements JSObject {
  external JSPromise<JSAny?> request(JSString name, JSFunction callback);
}

// Serialize read-modify-write operations across browser tabs on secure origins.
Future<void> withWalletLock(Future<void> Function() operation) async {
  final locks = _locks;
  if (locks == null) return operation();
  await locks
      .request('pakidakali-wallet'.toJS, ((JSAny? _) => operation().toJS).toJS)
      .toDart;
}
