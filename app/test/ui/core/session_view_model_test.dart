import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenci_evim/data/repositories/house/house_repository.dart';
import 'package:ogrenci_evim/data/services/preferences_service.dart';
import 'package:ogrenci_evim/ui/core/session_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories/auth/fake_auth_repository.dart';
import '../../data/repositories/house/fake_house_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAuthRepository auth;
  late FakeHouseRepository houses;
  late PreferencesService preferences;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    auth = FakeAuthRepository();
    houses = FakeHouseRepository(currentUserId: () => auth.currentUserId);
    preferences = PreferencesService();
  });

  /// Lets the session react to the auth stream.
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<SessionViewModel> start() async {
    final session = SessionViewModel(auth, houses, preferences);
    await settle();
    return session;
  }

  test('nobody is signed in at first', () async {
    final session = await start();
    expect(session.isLoading, isFalse);
    expect(session.isSignedIn, isFalse);
    expect(session.hasHouse, isFalse);
  });

  test('a new user has no house', () async {
    final session = await start();
    await session.register('ayse@test.com', 'secret1');
    await settle();
    expect(session.isSignedIn, isTrue);
    expect(session.hasHouse, isFalse);
  });

  test('createHouse opens the house with the user as member', () async {
    auth.switchTo('ayse');
    final session = await start();
    final house = await session.createHouse('Avcılar Evi', 'Ayşe');

    expect(session.house?.id, house.id);
    expect(session.currentMember?.name, 'Ayşe');
    expect(session.currentMember?.userId, 'ayse');
    expect(await preferences.getCurrentHouseId(), house.id);
    expect(houses.syncing, house.id);
  });

  test('signing in on a new phone finds the user\'s house', () async {
    auth.switchTo('ayse');
    final first = await start();
    await first.createHouse('Avcılar Evi', 'Ayşe');

    // A new phone: nothing saved.
    SharedPreferences.setMockInitialValues({});
    auth.switchTo(null);
    final session = SessionViewModel(auth, houses, PreferencesService());
    await settle();
    auth.switchTo('ayse');
    await settle();
    expect(session.house?.name, 'Avcılar Evi');
    expect(session.currentMember?.name, 'Ayşe');
  });

  test('the current member is the one of the signed in user', () async {
    auth.switchTo('ayse');
    final session = await start();
    final house = await session.createHouse('Avcılar Evi', 'Ayşe');
    houses.addMember(house.id, 'Mehmet', 'mehmet');
    await settle();
    expect(session.members.map((m) => m.name), ['Ayşe', 'Mehmet']);
    expect(session.currentMember?.name, 'Ayşe');

    auth.switchTo('mehmet');
    await settle();
    expect(session.currentMember?.name, 'Mehmet');
    expect(session.memberName('m1'), 'Ayşe');
  });

  test('joinHouse adds the user to the house with the code', () async {
    houses.currentUserId = () => 'ayse';
    await houses.createHouse('Avcılar Evi', 'Ayşe');
    houses.currentUserId = () => auth.currentUserId;

    auth.switchTo('mehmet');
    final session = await start();
    await session.joinHouse(' k7q2xm ', 'Mehmet');
    expect(session.house?.name, 'Avcılar Evi');
    expect(session.currentMember?.name, 'Mehmet');
  });

  test('joinHouse throws for a wrong code', () async {
    auth.switchTo('ayse');
    final session = await start();
    expect(
      () => session.joinHouse('WRONG1', 'Mehmet'),
      throwsA(isA<InviteCodeNotFoundException>()),
    );
  });

  test('signing out forgets the house on this phone', () async {
    auth.switchTo('ayse');
    final session = await start();
    await session.createHouse('Avcılar Evi', 'Ayşe');

    await session.signOut();
    await settle();
    expect(session.isSignedIn, isFalse);
    expect(session.hasHouse, isFalse);
    expect(await preferences.getCurrentHouseId(), isNull);
    expect(houses.syncing, isNull);
    expect(houses.houses, hasLength(1), reason: 'the house is not deleted');
  });

  group('leaveHouse', () {
    test('closes the house; the member is kept as left', () async {
      auth.switchTo('ayse');
      final session = await start();
      final house = await session.createHouse('Avcılar Evi', 'Ayşe');
      final me = session.currentMember!;
      houses.addMember(house.id, 'Mehmet', 'mehmet');

      await session.leaveHouse();

      expect(session.hasHouse, isFalse);
      expect(session.house, isNull);
      expect(await preferences.getCurrentHouseId(), isNull);
      expect(houses.syncing, isNull);
      expect(houses.members.firstWhere((m) => m.id == me.id).hasLeft, isTrue);
    });

    test('housemates no longer list a member who left, but old bills still '
        'show their name', () async {
      auth.switchTo('ayse');
      final session = await start();
      final house = await session.createHouse('Avcılar Evi', 'Ayşe');
      final mehmet = houses.addMember(house.id, 'Mehmet', 'mehmet');
      await settle();
      expect(session.members.map((m) => m.name), ['Ayşe', 'Mehmet']);

      houses.leftElsewhere(mehmet.id);
      await settle();

      expect(session.members.map((m) => m.name), ['Ayşe']);
      expect(session.memberName(mehmet.id), 'Mehmet');
    });

    test('nothing changes when leaving fails without internet', () async {
      auth.switchTo('ayse');
      final session = await start();
      final house = await session.createHouse('Avcılar Evi', 'Ayşe');
      houses.failLeaving = true;

      await expectLater(session.leaveHouse(), throwsA(isA<OfflineException>()));

      expect(session.house?.id, house.id);
      expect(session.hasHouse, isTrue);
    });

    test('joining again with the invite code brings the member back', () async {
      auth.switchTo('ayse');
      final session = await start();
      final house = await session.createHouse('Avcılar Evi', 'Ayşe');
      final me = session.currentMember!;
      await session.leaveHouse();

      await session.joinHouse(house.inviteCode, 'Ayşe');

      expect(session.currentMember?.id, me.id);
      expect(session.hasHouse, isTrue);
    });
  });
}
