import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_orders/core/errors/app_exception.dart';
import 'package:parallax_orders/core/utils/load_state.dart';
import 'package:parallax_orders/features/notifications/model/app_notification.dart';
import 'package:parallax_orders/features/notifications/repository/notifications_repository.dart';
import 'package:parallax_orders/features/notifications/viewmodel/notifications_viewmodel.dart';

class MockNotificationsRepository extends Mock implements NotificationsRepository {}

AppNotification note(
  String id, {
  String? userId,
  bool isRead = false,
  List<String> readBy = const [],
}) =>
    AppNotification(
      id: id,
      type: 'remark_created',
      title: 'Title $id',
      body: 'Body',
      orderNumber: 'CFC0060300',
      userId: userId,
      isRead: isRead,
      readBy: readBy,
    );

void main() {
  late MockNotificationsRepository repo;
  late StreamController<List<AppNotification>> stream;
  late NotificationsViewModel vm;

  setUpAll(() => registerFallbackValue(<AppNotification>[]));

  setUp(() {
    repo = MockNotificationsRepository();
    stream = StreamController<List<AppNotification>>.broadcast();
    when(() => repo.watch('u1')).thenAnswer((_) => stream.stream);
    vm = NotificationsViewModel(repo);
  });

  tearDown(() async {
    vm.dispose();
    unawaited(stream.close());
  });

  test('before login the list is empty and nothing is unread', () {
    expect(vm.state, LoadState.success);
    expect(vm.items, isEmpty);
    expect(vm.unreadCount, 0);
  });

  test('bind starts loading, then shows what the stream delivers', () async {
    vm.bind('u1');
    expect(vm.state, LoadState.loading);

    stream.add([note('a', userId: 'u1'), note('b')]);
    await pumpEventQueue();

    expect(vm.state, LoadState.success);
    expect(vm.items, hasLength(2));
  });

  test('unread count: personal uses isRead, shared uses readBy', () async {
    vm.bind('u1');
    stream.add([
      note('personal-unread', userId: 'u1'),
      note('personal-read', userId: 'u1', isRead: true),
      note('shared-unread'),
      note('shared-read', readBy: const ['u1']),
      note('shared-read-by-other', readBy: const ['u2']),
    ]);
    await pumpEventQueue();

    // personal-unread, shared-unread and shared-read-by-other
    expect(vm.unreadCount, 3);
  });

  test('a stream error shows a friendly message and retry listens again', () async {
    vm.bind('u1');
    stream.addError(const AppException('No internet connection.'));
    await pumpEventQueue();

    expect(vm.state, LoadState.error);
    expect(vm.errorMessage, 'No internet connection.');

    vm.retry();
    expect(vm.state, LoadState.loading);
  });

  test('markRead saves an unread notification and skips a read one', () async {
    final unread = note('a', userId: 'u1');
    final read = note('b', userId: 'u1', isRead: true);
    when(() => repo.markRead(unread, 'u1')).thenAnswer((_) async {});
    vm.bind('u1');

    expect(await vm.markRead(unread), isTrue);
    expect(await vm.markRead(read), isTrue);

    verify(() => repo.markRead(unread, 'u1')).called(1);
    verifyNever(() => repo.markRead(read, 'u1'));
  });

  test('markRead reports a failed save', () async {
    final unread = note('a');
    when(() => repo.markRead(unread, 'u1')).thenThrow(Exception('boom'));
    vm.bind('u1');

    expect(await vm.markRead(unread), isFalse);
  });

  test('markAllRead sends only the unread ones', () async {
    when(() => repo.markAllRead(any(), 'u1')).thenAnswer((_) async {});
    vm.bind('u1');
    stream.add([note('a'), note('b', readBy: const ['u1'])]);
    await pumpEventQueue();

    expect(await vm.markAllRead(), isNull);

    final sent = verify(() => repo.markAllRead(captureAny(), 'u1')).captured.single
        as List<AppNotification>;
    expect(sent.map((n) => n.id), ['a']);
  });

  test('markAllRead returns the error message when saving fails', () async {
    when(() => repo.markAllRead(any(), 'u1'))
        .thenThrow(const AppException('No connection.'));
    vm.bind('u1');
    stream.add([note('a')]);
    await pumpEventQueue();

    expect(await vm.markAllRead(), 'No connection.');
  });

  test('a push tapped before the list loads is marked read once it arrives', () async {
    final first = note('a');
    when(() => repo.markRead(first, 'u1')).thenAnswer((_) async {});
    vm.bind('u1');

    await vm.markReadById('a'); // list is still empty
    stream.add([first]);
    await pumpEventQueue();

    verify(() => repo.markRead(first, 'u1')).called(1);
  });

  test('logging out clears the list', () async {
    vm.bind('u1');
    stream.add([note('a')]);
    await pumpEventQueue();
    expect(vm.items, isNotEmpty);

    vm.bind(null);

    expect(vm.items, isEmpty);
    expect(vm.unreadCount, 0);
    expect(vm.state, LoadState.success);
  });
}