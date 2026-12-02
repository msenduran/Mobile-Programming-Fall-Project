// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Öğrenci Evim';

  @override
  String get tabBills => 'Faturalar';

  @override
  String get tabBalances => 'Borçlar';

  @override
  String get tabChat => 'Sohbet';

  @override
  String get billsEmptyTitle => 'Henüz fatura yok';

  @override
  String get billsEmptyMessage =>
      'Kira ve faturalar burada listelenecek: tutarı, son ödeme tarihi ve kimin ödediği.';

  @override
  String get balancesEmptyTitle => 'Borç yok';

  @override
  String get balancesEmptyMessage =>
      'Kimin kime ne kadar borcu olduğu burada görünecek.';

  @override
  String get chatEmptyTitle => 'Ev sohbeti';

  @override
  String get chatEmptyMessage => 'Ev arkadaşlarınla burada yazışabileceksin.';

  @override
  String billReminderTitle(String title) {
    return 'Yarın son gün: $title';
  }

  @override
  String get billReminderBody => 'Ödemeyi unutma.';

  @override
  String get billReminderChannelName => 'Fatura hatırlatmaları';

  @override
  String get categoryRent => 'Kira';

  @override
  String get categoryElectricity => 'Elektrik';

  @override
  String get categoryWater => 'Su';

  @override
  String get categoryGas => 'Doğalgaz';

  @override
  String get categoryInternet => 'İnternet';

  @override
  String get categoryOther => 'Diğer';

  @override
  String get welcomeTitle => 'Öğrenci Evim\'e hoş geldin';

  @override
  String get welcomeMessage =>
      'Kirayı ve faturaları ev arkadaşlarınla birlikte takip et. Başlamak için yeni bir ev oluştur ya da bir eve davet koduyla katıl.';

  @override
  String get createHouseButton => 'Ev oluştur';

  @override
  String get joinHouseButton => 'Davet koduyla katıl';

  @override
  String get createHouseTitle => 'Ev oluştur';

  @override
  String get joinHouseTitle => 'Eve katıl';

  @override
  String get houseNameLabel => 'Evin adı';

  @override
  String get houseNameHint => 'ör. Avcılar Evi';

  @override
  String get yourNameLabel => 'Adın';

  @override
  String get inviteCodeLabel => 'Davet kodu';

  @override
  String get inviteCodeHint => 'ör. K7Q2XM';

  @override
  String get fieldRequired => 'Bu alan boş bırakılamaz';

  @override
  String get inviteCodeNotFound => 'Bu koda sahip bir ev bulunamadı';

  @override
  String get genericError => 'Bir şeyler ters gitti, tekrar dene.';

  @override
  String get houseCreatedTitle => 'Ev oluşturuldu';

  @override
  String get houseCreatedMessage => 'Ev arkadaşların bu kodla eve katılabilir:';

  @override
  String get continueButton => 'Devam';

  @override
  String get copyInviteCode => 'Kodu kopyala';

  @override
  String get inviteCodeCopied => 'Davet kodu kopyalandı';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsHouseSection => 'Ev';

  @override
  String get settingsMembersSection => 'Ev arkadaşları';

  @override
  String get switchMemberHint =>
      'Uygulamayı kimin kullandığını seç. Prototipte tüm ev arkadaşları aynı telefonu kullanıyor.';

  @override
  String get addMemberButton => 'Ev arkadaşı ekle';

  @override
  String get addButton => 'Ekle';

  @override
  String get cancelButton => 'Vazgeç';

  @override
  String get leaveHouseButton => 'Bu telefonda evden çık';

  @override
  String get leaveHouseMessage =>
      'Ev ve faturaları silinmez. Davet koduyla tekrar katılabilirsin.';

  @override
  String get leaveButton => 'Çık';

  @override
  String currentMemberLabel(String name) {
    return 'Sen: $name';
  }

  @override
  String get memberNameLabel => 'Ev arkadaşının adı';

  @override
  String get settingsTooltip => 'Ayarlar';
}
