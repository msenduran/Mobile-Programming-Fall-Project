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
  String get chatEmptyMessage => 'Ev arkadaşlarına ilk mesajı sen yaz.';

  @override
  String get chatInputHint => 'Mesaj yaz';

  @override
  String get chatSendTooltip => 'Gönder';

  @override
  String get chatLoadErrorTitle => 'Mesajlar yüklenemedi';

  @override
  String get chatLoadErrorMessage => 'Biraz sonra tekrar dene.';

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
  String get shoppingTitle => 'Alışveriş listesi';

  @override
  String get shoppingItemName => 'Ürün adı';

  @override
  String get shoppingAdd => 'Ürün ekle';

  @override
  String get shoppingClearBought => 'Alınanları temizle';

  @override
  String get shoppingEmpty => 'Henüz alışveriş ürünü yok';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsHouseSection => 'Ev';

  @override
  String get settingsMembersSection => 'Ev arkadaşları';

  @override
  String get cancelButton => 'Vazgeç';

  @override
  String currentMemberLabel(String name) {
    return 'Sen: $name';
  }

  @override
  String get settingsTooltip => 'Ayarlar';

  @override
  String get addBillTitle => 'Fatura ekle';

  @override
  String get billTitleLabel => 'Başlık';

  @override
  String get billTitleHint => 'ör. Kasım elektrik';

  @override
  String get billCategoryLabel => 'Tür';

  @override
  String get billAmountLabel => 'Tutar (₺)';

  @override
  String get billAmountHint => 'ör. 1250,50';

  @override
  String get billDueDateLabel => 'Son ödeme tarihi';

  @override
  String get repeatMonthlyLabel => 'Her ay tekrarla';

  @override
  String get repeatMonthlyHint =>
      'Son ödeme günü geçince gelecek ayın faturası kendiliğinden eklenir';

  @override
  String billRepeatsMonthly(int day) {
    return 'Her ayın $day. günü tekrarlanır';
  }

  @override
  String get stopRepeatingButton => 'Durdur';

  @override
  String get stopRepeatingTitle => 'Tekrar durdurulsun mu?';

  @override
  String get stopRepeatingMessage =>
      'Bu fatura gelecek aylarda artık kendiliğinden eklenmez. Daha önce eklenen faturalar kalır.';

  @override
  String get billSharedByLabel => 'Kimler paylaşıyor';

  @override
  String get amountInvalid => 'Geçerli bir tutar gir';

  @override
  String get amountNotPositive => 'Tutar sıfırdan büyük olmalı';

  @override
  String get noMemberSelected => 'En az bir kişi seç';

  @override
  String get billSplitLabel => 'Nasıl bölünsün';

  @override
  String get billSplitEqual => 'Eşit';

  @override
  String get billSplitCustom => 'Farklı tutarlar';

  @override
  String shareAmountsLeft(String amount) {
    return 'Paylaştırılacak $amount kaldı';
  }

  @override
  String shareAmountsOver(String amount) {
    return 'Paylar faturayı $amount aşıyor';
  }

  @override
  String shareAmountsMismatch(String sum, String total) {
    return 'Payların toplamı $sum, fatura ise $total';
  }

  @override
  String get saveButton => 'Kaydet';

  @override
  String get billUnpaid => 'Ödenmedi';

  @override
  String billPaidBy(String name) {
    return '$name ödedi';
  }

  @override
  String get billOverdue => 'Gecikti';

  @override
  String billDueOn(String date) {
    return 'Son gün: $date';
  }

  @override
  String get billDetailTitle => 'Fatura';

  @override
  String get billSharesSection => 'Kişi başı paylar';

  @override
  String get shareStatusPayer => 'Faturayı ödedi';

  @override
  String get shareStatusPaid => 'Payını verdi';

  @override
  String get shareStatusOwes => 'Payını vermedi';

  @override
  String get shareStatusWaiting => 'Fatura henüz ödenmedi';

  @override
  String get iPaidBillButton => 'Bu faturayı ben ödedim';

  @override
  String get iPaidShareButton => 'Payımı ödedim';

  @override
  String get editBillTitle => 'Faturayı düzenle';

  @override
  String get deleteBillTooltip => 'Faturayı sil';

  @override
  String get deleteBillTitle => 'Fatura silinsin mi?';

  @override
  String get deleteBillMessage => 'Fatura ve paylar kalıcı olarak silinir.';

  @override
  String get deleteButton => 'Sil';

  @override
  String memberYou(String name) {
    return '$name (sen)';
  }

  @override
  String get balanceYouOwe => 'Borcun';

  @override
  String get balanceYouGet => 'Alacağın';

  @override
  String get balancesAllDebts => 'Evdeki tüm borçlar';

  @override
  String get balancesHowToSettle =>
      'Borç, fatura detayında \"Payımı ödedim\" ile kapanır.';

  @override
  String get signInTitle => 'Giriş yap';

  @override
  String get registerTitle => 'Hesap oluştur';

  @override
  String get emailLabel => 'E-posta';

  @override
  String get passwordLabel => 'Şifre';

  @override
  String get signInButton => 'Giriş yap';

  @override
  String get registerButton => 'Kayıt ol';

  @override
  String get switchToRegister => 'Hesabın yok mu? Kayıt ol';

  @override
  String get switchToSignIn => 'Zaten hesabın var mı? Giriş yap';

  @override
  String get authInvalidEmail => 'Geçerli bir e-posta adresi gir';

  @override
  String get authWrongCredentials => 'E-posta veya şifre yanlış';

  @override
  String get authEmailInUse => 'Bu e-posta ile zaten bir hesap var';

  @override
  String get authWeakPassword => 'Şifre en az 6 karakter olmalı';

  @override
  String get offlineError => 'Bunun için internet bağlantısı gerekli';

  @override
  String get signOutButton => 'Çıkış yap';

  @override
  String get leaveHouseButton => 'Evden ayrıl';

  @override
  String get leaveHouseTitle => 'Evden ayrılınsın mı?';

  @override
  String leaveHouseMessage(String house) {
    return '$house evinden ayrılırsın ve ev bu telefondan silinir. Eski faturalarda adın görünmeye devam eder. Davet koduyla tekrar katılabilirsin.';
  }

  @override
  String get cannotLeaveTitle => 'Henüz ayrılamazsın';

  @override
  String get cannotLeaveIntro =>
      'Ayrılmadan önce bunların kapanması gerekiyor:';

  @override
  String cannotLeaveOwes(String amount) {
    return 'Ev arkadaşlarına $amount borcun var';
  }

  @override
  String cannotLeaveOwed(String amount) {
    return 'Ev arkadaşlarının sana $amount borcu var';
  }

  @override
  String cannotLeaveUnpaid(int count) {
    return '$count ödenmemiş faturada payın var';
  }

  @override
  String cannotLeaveMonthly(int count) {
    return '$count aylık faturada payın var: önce tekrarını durdur';
  }

  @override
  String get okButton => 'Tamam';

  @override
  String get signOutMessage =>
      'Bu telefondaki kopya silinir. Ev ve faturalar hesabında kalır, tekrar giriş yapınca geri gelir.';

  @override
  String get membersHint =>
      'Ev arkadaşların bu davet koduyla kendi telefonlarından katılır.';

  @override
  String get spendingSummaryTitle => 'Aylık harcama';

  @override
  String spendingThisMonth(String amount) {
    return 'Bu ay: $amount';
  }

  @override
  String get spendingPreviousMonth => 'Önceki ay';

  @override
  String get spendingNextMonth => 'Sonraki ay';

  @override
  String get spendingMonthTotal => 'Ayın toplamı';

  @override
  String spendingBillCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fatura',
      one: '1 fatura',
    );
    return '$_temp0';
  }

  @override
  String get choresTitle => 'Ev işleri';

  @override
  String get choreName => 'Görev adı';

  @override
  String get choreAdd => 'Görev ekle';

  @override
  String get choresEmpty => 'Henüz ev işi yok';

  @override
  String get choreThisWeek => 'Bu hafta';

  @override
  String get choreDone => 'Yapıldı';

  @override
  String get choreCompleted => 'Bu hafta tamamlandı';

  @override
  String get choreNoDuty => 'Görevli yok';

  @override
  String get choreMemberLeft => 'evden ayrıldı';

  @override
  String get choreDeleteTitle => 'Ev işi silinsin mi?';

  @override
  String get choreDeleteMessage =>
      'Ev işi ve nöbet sırası herkes için silinir.';

  @override
  String get spendingByCategory => 'Kategorilere göre';

  @override
  String get spendingEmptyTitle => 'Bu ay fatura yok';

  @override
  String get spendingEmptyMessage =>
      'Son ödeme tarihi bu ayda olan faturalar burada toplanır.';

  @override
  String get billAllSharesPaid => 'Herkes payını ödedi';

  @override
  String get iPaidRestButton => 'Kalanını ben ödedim';

  @override
  String get billPayHint =>
      'Faturanın tamamını sen ödediysen üstteki, sadece kendi payını ödediysen alttaki butona bas.';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistem';

  @override
  String get settingsThemeLight => 'Açık';

  @override
  String get settingsThemeDark => 'Koyu';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsLanguageTurkish => 'Türkçe';

  @override
  String get settingsLanguageEnglish => 'English';
}
