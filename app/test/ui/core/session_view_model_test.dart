import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenci_evim/data/repositories/house/house_repository.dart';
import 'package:ogrenci_evim/data/services/preferences_service.dart';
import 'package:ogrenci_evim/ui/core/session_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories/house/fake_house_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHouseRepository houses;
  late PreferencesService preferences;
  late SessionViewModel session;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    houses = FakeHouseRepository();
    preferences = PreferencesService();
    session = SessionViewModel(houses, preferences);
  });

  test('starts without a house when nothing is saved', () async {
    expect(session.isLoading, isTrue);
    await session.load();
    expect(session.isLoading, isFalse);
    expect(session.hasHouse, isFalse);
  });

  test('createHouse opens the house and saves the ids', () async {
    await session.load();
    final house = await session.createHouse('Avcılar Evi', 'Ayşe');

    expect(session.house?.id, house.id);
    expect(session.currentMember?.name, 'Ayşe');
    expect(await preferences.getCurrentHouseId(), house.id);
    expect(await preferences.getCurrentMemberId(), session.currentMember!.id);
  });

  test('load opens the saved house after a restart', () async {
    await session.createHouse('Avcılar Evi', 'Ayşe');

    final restarted = SessionViewModel(houses, preferences);
    await restarted.load();
    expect(restarted.house?.name, 'Avcılar Evi');
    expect(restarted.currentMember?.name, 'Ayşe');
  });

  test('load clears saved ids of a house that no longer exists', () async {
    await preferences.setCurrentHouseId('gone');
    await preferences.setCurrentMemberId('gone');

    await session.load();
    expect(session.hasHouse, isFalse);
    expect(await preferences.getCurrentHouseId(), isNull);
  });

  test('joinHouse adds a member to the house with the code', () async {
    await session.createHouse('Avcılar Evi', 'Ayşe');
    final other = SessionViewModel(houses, PreferencesService());

    await other.joinHouse(' k7q2xm ', 'Mehmet');
    expect(other.house?.name, 'Avcılar Evi');
    expect(other.members.map((m) => m.name), ['Ayşe', 'Mehmet']);
    expect(other.currentMember?.name, 'Mehmet');
  });

  test('joinHouse throws for a wrong code', () async {
    await session.load();
    expect(
      () => session.joinHouse('WRONG1', 'Mehmet'),
      throwsA(isA<InviteCodeNotFoundException>()),
    );
  });

  test('addMember and switchMember change the current member', () async {
    await session.createHouse('Avcılar Evi', 'Ayşe');
    await session.addMember('Samet');
    expect(session.currentMember?.name, 'Ayşe');

    final samet = session.members.firstWhere((m) => m.name == 'Samet');
    await session.switchMember(samet.id);
    expect(session.currentMember?.name, 'Samet');
    expect(await preferences.getCurrentMemberId(), samet.id);
    expect(session.memberName(samet.id), 'Samet');
  });

  test('leaveHouse forgets the house on this phone', () async {
    await session.createHouse('Avcılar Evi', 'Ayşe');
    await session.leaveHouse();

    expect(session.hasHouse, isFalse);
    expect(await preferences.getCurrentHouseId(), isNull);
    expect(houses.houses, hasLength(1), reason: 'the house is not deleted');
  });
}
