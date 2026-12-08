import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci Evim'**
  String get appTitle;

  /// No description provided for @tabBills.
  ///
  /// In tr, this message translates to:
  /// **'Faturalar'**
  String get tabBills;

  /// No description provided for @tabBalances.
  ///
  /// In tr, this message translates to:
  /// **'Borçlar'**
  String get tabBalances;

  /// No description provided for @tabChat.
  ///
  /// In tr, this message translates to:
  /// **'Sohbet'**
  String get tabChat;

  /// No description provided for @billsEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz fatura yok'**
  String get billsEmptyTitle;

  /// No description provided for @billsEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Kira ve faturalar burada listelenecek: tutarı, son ödeme tarihi ve kimin ödediği.'**
  String get billsEmptyMessage;

  /// No description provided for @balancesEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Borç yok'**
  String get balancesEmptyTitle;

  /// No description provided for @balancesEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Kimin kime ne kadar borcu olduğu burada görünecek.'**
  String get balancesEmptyMessage;

  /// No description provided for @chatEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ev sohbeti'**
  String get chatEmptyTitle;

  /// No description provided for @chatEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Ev arkadaşlarına ilk mesajı sen yaz.'**
  String get chatEmptyMessage;

  /// No description provided for @chatInputHint.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj yaz'**
  String get chatInputHint;

  /// No description provided for @chatSendTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get chatSendTooltip;

  /// No description provided for @chatLoadErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Mesajlar yüklenemedi'**
  String get chatLoadErrorTitle;

  /// No description provided for @chatLoadErrorMessage.
  ///
  /// In tr, this message translates to:
  /// **'Biraz sonra tekrar dene.'**
  String get chatLoadErrorMessage;

  /// Notification title one day before a bill is due
  ///
  /// In tr, this message translates to:
  /// **'Yarın son gün: {title}'**
  String billReminderTitle(String title);

  /// No description provided for @billReminderBody.
  ///
  /// In tr, this message translates to:
  /// **'Ödemeyi unutma.'**
  String get billReminderBody;

  /// No description provided for @billReminderChannelName.
  ///
  /// In tr, this message translates to:
  /// **'Fatura hatırlatmaları'**
  String get billReminderChannelName;

  /// No description provided for @categoryRent.
  ///
  /// In tr, this message translates to:
  /// **'Kira'**
  String get categoryRent;

  /// No description provided for @categoryElectricity.
  ///
  /// In tr, this message translates to:
  /// **'Elektrik'**
  String get categoryElectricity;

  /// No description provided for @categoryWater.
  ///
  /// In tr, this message translates to:
  /// **'Su'**
  String get categoryWater;

  /// No description provided for @categoryGas.
  ///
  /// In tr, this message translates to:
  /// **'Doğalgaz'**
  String get categoryGas;

  /// No description provided for @categoryInternet.
  ///
  /// In tr, this message translates to:
  /// **'İnternet'**
  String get categoryInternet;

  /// No description provided for @categoryOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get categoryOther;

  /// No description provided for @welcomeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci Evim\'e hoş geldin'**
  String get welcomeTitle;

  /// No description provided for @welcomeMessage.
  ///
  /// In tr, this message translates to:
  /// **'Kirayı ve faturaları ev arkadaşlarınla birlikte takip et. Başlamak için yeni bir ev oluştur ya da bir eve davet koduyla katıl.'**
  String get welcomeMessage;

  /// No description provided for @createHouseButton.
  ///
  /// In tr, this message translates to:
  /// **'Ev oluştur'**
  String get createHouseButton;

  /// No description provided for @joinHouseButton.
  ///
  /// In tr, this message translates to:
  /// **'Davet koduyla katıl'**
  String get joinHouseButton;

  /// No description provided for @createHouseTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ev oluştur'**
  String get createHouseTitle;

  /// No description provided for @joinHouseTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eve katıl'**
  String get joinHouseTitle;

  /// No description provided for @houseNameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Evin adı'**
  String get houseNameLabel;

  /// No description provided for @houseNameHint.
  ///
  /// In tr, this message translates to:
  /// **'ör. Avcılar Evi'**
  String get houseNameHint;

  /// No description provided for @yourNameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Adın'**
  String get yourNameLabel;

  /// No description provided for @inviteCodeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodu'**
  String get inviteCodeLabel;

  /// No description provided for @inviteCodeHint.
  ///
  /// In tr, this message translates to:
  /// **'ör. K7Q2XM'**
  String get inviteCodeHint;

  /// No description provided for @fieldRequired.
  ///
  /// In tr, this message translates to:
  /// **'Bu alan boş bırakılamaz'**
  String get fieldRequired;

  /// No description provided for @inviteCodeNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Bu koda sahip bir ev bulunamadı'**
  String get inviteCodeNotFound;

  /// No description provided for @genericError.
  ///
  /// In tr, this message translates to:
  /// **'Bir şeyler ters gitti, tekrar dene.'**
  String get genericError;

  /// No description provided for @houseCreatedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ev oluşturuldu'**
  String get houseCreatedTitle;

  /// No description provided for @houseCreatedMessage.
  ///
  /// In tr, this message translates to:
  /// **'Ev arkadaşların bu kodla eve katılabilir:'**
  String get houseCreatedMessage;

  /// No description provided for @continueButton.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get continueButton;

  /// No description provided for @copyInviteCode.
  ///
  /// In tr, this message translates to:
  /// **'Kodu kopyala'**
  String get copyInviteCode;

  /// No description provided for @inviteCodeCopied.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodu kopyalandı'**
  String get inviteCodeCopied;

  /// No description provided for @shoppingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Alışveriş listesi'**
  String get shoppingTitle;

  /// No description provided for @shoppingItemName.
  ///
  /// In tr, this message translates to:
  /// **'Ürün adı'**
  String get shoppingItemName;

  /// No description provided for @shoppingAdd.
  ///
  /// In tr, this message translates to:
  /// **'Ürün ekle'**
  String get shoppingAdd;

  /// No description provided for @shoppingClearBought.
  ///
  /// In tr, this message translates to:
  /// **'Alınanları temizle'**
  String get shoppingClearBought;

  /// No description provided for @shoppingEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz alışveriş ürünü yok'**
  String get shoppingEmpty;

  /// No description provided for @settingsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settingsTitle;

  /// No description provided for @settingsHouseSection.
  ///
  /// In tr, this message translates to:
  /// **'Ev'**
  String get settingsHouseSection;

  /// No description provided for @settingsMembersSection.
  ///
  /// In tr, this message translates to:
  /// **'Ev arkadaşları'**
  String get settingsMembersSection;

  /// No description provided for @cancelButton.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancelButton;

  /// Shown under the house name on the home screen
  ///
  /// In tr, this message translates to:
  /// **'Sen: {name}'**
  String currentMemberLabel(String name);

  /// No description provided for @settingsTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settingsTooltip;

  /// No description provided for @addBillTitle.
  ///
  /// In tr, this message translates to:
  /// **'Fatura ekle'**
  String get addBillTitle;

  /// No description provided for @billTitleLabel.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get billTitleLabel;

  /// No description provided for @billTitleHint.
  ///
  /// In tr, this message translates to:
  /// **'ör. Kasım elektrik'**
  String get billTitleHint;

  /// No description provided for @billCategoryLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tür'**
  String get billCategoryLabel;

  /// No description provided for @billAmountLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tutar (₺)'**
  String get billAmountLabel;

  /// No description provided for @billAmountHint.
  ///
  /// In tr, this message translates to:
  /// **'ör. 1250,50'**
  String get billAmountHint;

  /// No description provided for @billDueDateLabel.
  ///
  /// In tr, this message translates to:
  /// **'Son ödeme tarihi'**
  String get billDueDateLabel;

  /// No description provided for @repeatMonthlyLabel.
  ///
  /// In tr, this message translates to:
  /// **'Her ay tekrarla'**
  String get repeatMonthlyLabel;

  /// No description provided for @repeatMonthlyHint.
  ///
  /// In tr, this message translates to:
  /// **'Son ödeme günü geçince gelecek ayın faturası kendiliğinden eklenir'**
  String get repeatMonthlyHint;

  /// No description provided for @billRepeatsMonthly.
  ///
  /// In tr, this message translates to:
  /// **'Her ayın {day}. günü tekrarlanır'**
  String billRepeatsMonthly(int day);

  /// No description provided for @stopRepeatingButton.
  ///
  /// In tr, this message translates to:
  /// **'Durdur'**
  String get stopRepeatingButton;

  /// No description provided for @stopRepeatingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar durdurulsun mu?'**
  String get stopRepeatingTitle;

  /// No description provided for @stopRepeatingMessage.
  ///
  /// In tr, this message translates to:
  /// **'Bu fatura gelecek aylarda artık kendiliğinden eklenmez. Daha önce eklenen faturalar kalır.'**
  String get stopRepeatingMessage;

  /// No description provided for @billSharedByLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kimler paylaşıyor'**
  String get billSharedByLabel;

  /// No description provided for @amountInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir tutar gir'**
  String get amountInvalid;

  /// No description provided for @amountNotPositive.
  ///
  /// In tr, this message translates to:
  /// **'Tutar sıfırdan büyük olmalı'**
  String get amountNotPositive;

  /// No description provided for @noMemberSelected.
  ///
  /// In tr, this message translates to:
  /// **'En az bir kişi seç'**
  String get noMemberSelected;

  /// No description provided for @billSplitLabel.
  ///
  /// In tr, this message translates to:
  /// **'Nasıl bölünsün'**
  String get billSplitLabel;

  /// No description provided for @billSplitEqual.
  ///
  /// In tr, this message translates to:
  /// **'Eşit'**
  String get billSplitEqual;

  /// No description provided for @billSplitCustom.
  ///
  /// In tr, this message translates to:
  /// **'Farklı tutarlar'**
  String get billSplitCustom;

  /// No description provided for @shareAmountsLeft.
  ///
  /// In tr, this message translates to:
  /// **'Paylaştırılacak {amount} kaldı'**
  String shareAmountsLeft(String amount);

  /// No description provided for @shareAmountsOver.
  ///
  /// In tr, this message translates to:
  /// **'Paylar faturayı {amount} aşıyor'**
  String shareAmountsOver(String amount);

  /// No description provided for @shareAmountsMismatch.
  ///
  /// In tr, this message translates to:
  /// **'Payların toplamı {sum}, fatura ise {total}'**
  String shareAmountsMismatch(String sum, String total);

  /// No description provided for @saveButton.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get saveButton;

  /// No description provided for @billUnpaid.
  ///
  /// In tr, this message translates to:
  /// **'Ödenmedi'**
  String get billUnpaid;

  /// No description provided for @billPaidBy.
  ///
  /// In tr, this message translates to:
  /// **'{name} ödedi'**
  String billPaidBy(String name);

  /// No description provided for @billOverdue.
  ///
  /// In tr, this message translates to:
  /// **'Gecikti'**
  String get billOverdue;

  /// No description provided for @billDueOn.
  ///
  /// In tr, this message translates to:
  /// **'Son gün: {date}'**
  String billDueOn(String date);

  /// No description provided for @billDetailTitle.
  ///
  /// In tr, this message translates to:
  /// **'Fatura'**
  String get billDetailTitle;

  /// No description provided for @billSharesSection.
  ///
  /// In tr, this message translates to:
  /// **'Kişi başı paylar'**
  String get billSharesSection;

  /// No description provided for @shareStatusPayer.
  ///
  /// In tr, this message translates to:
  /// **'Faturayı ödedi'**
  String get shareStatusPayer;

  /// No description provided for @shareStatusPaid.
  ///
  /// In tr, this message translates to:
  /// **'Payını verdi'**
  String get shareStatusPaid;

  /// No description provided for @shareStatusOwes.
  ///
  /// In tr, this message translates to:
  /// **'Payını vermedi'**
  String get shareStatusOwes;

  /// No description provided for @shareStatusWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Fatura henüz ödenmedi'**
  String get shareStatusWaiting;

  /// No description provided for @iPaidBillButton.
  ///
  /// In tr, this message translates to:
  /// **'Bu faturayı ben ödedim'**
  String get iPaidBillButton;

  /// No description provided for @iPaidShareButton.
  ///
  /// In tr, this message translates to:
  /// **'Payımı ödedim'**
  String get iPaidShareButton;

  /// No description provided for @editBillTitle.
  ///
  /// In tr, this message translates to:
  /// **'Faturayı düzenle'**
  String get editBillTitle;

  /// No description provided for @deleteBillTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Faturayı sil'**
  String get deleteBillTooltip;

  /// No description provided for @deleteBillTitle.
  ///
  /// In tr, this message translates to:
  /// **'Fatura silinsin mi?'**
  String get deleteBillTitle;

  /// No description provided for @deleteBillMessage.
  ///
  /// In tr, this message translates to:
  /// **'Fatura ve paylar kalıcı olarak silinir.'**
  String get deleteBillMessage;

  /// No description provided for @deleteButton.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get deleteButton;

  /// No description provided for @memberYou.
  ///
  /// In tr, this message translates to:
  /// **'{name} (sen)'**
  String memberYou(String name);

  /// No description provided for @balanceYouOwe.
  ///
  /// In tr, this message translates to:
  /// **'Borcun'**
  String get balanceYouOwe;

  /// No description provided for @balanceYouGet.
  ///
  /// In tr, this message translates to:
  /// **'Alacağın'**
  String get balanceYouGet;

  /// No description provided for @balancesAllDebts.
  ///
  /// In tr, this message translates to:
  /// **'Evdeki tüm borçlar'**
  String get balancesAllDebts;

  /// No description provided for @balancesHowToSettle.
  ///
  /// In tr, this message translates to:
  /// **'Borç, fatura detayında \"Payımı ödedim\" ile kapanır.'**
  String get balancesHowToSettle;

  /// No description provided for @signInTitle.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yap'**
  String get signInTitle;

  /// No description provided for @registerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesap oluştur'**
  String get registerTitle;

  /// No description provided for @emailLabel.
  ///
  /// In tr, this message translates to:
  /// **'E-posta'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In tr, this message translates to:
  /// **'Şifre'**
  String get passwordLabel;

  /// No description provided for @signInButton.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yap'**
  String get signInButton;

  /// No description provided for @registerButton.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt ol'**
  String get registerButton;

  /// No description provided for @switchToRegister.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın yok mu? Kayıt ol'**
  String get switchToRegister;

  /// No description provided for @switchToSignIn.
  ///
  /// In tr, this message translates to:
  /// **'Zaten hesabın var mı? Giriş yap'**
  String get switchToSignIn;

  /// No description provided for @authInvalidEmail.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir e-posta adresi gir'**
  String get authInvalidEmail;

  /// No description provided for @authWrongCredentials.
  ///
  /// In tr, this message translates to:
  /// **'E-posta veya şifre yanlış'**
  String get authWrongCredentials;

  /// No description provided for @authEmailInUse.
  ///
  /// In tr, this message translates to:
  /// **'Bu e-posta ile zaten bir hesap var'**
  String get authEmailInUse;

  /// No description provided for @authWeakPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifre en az 6 karakter olmalı'**
  String get authWeakPassword;

  /// No description provided for @offlineError.
  ///
  /// In tr, this message translates to:
  /// **'Bunun için internet bağlantısı gerekli'**
  String get offlineError;

  /// No description provided for @signOutButton.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yap'**
  String get signOutButton;

  /// No description provided for @leaveHouseButton.
  ///
  /// In tr, this message translates to:
  /// **'Evden ayrıl'**
  String get leaveHouseButton;

  /// No description provided for @leaveHouseTitle.
  ///
  /// In tr, this message translates to:
  /// **'Evden ayrılınsın mı?'**
  String get leaveHouseTitle;

  /// No description provided for @leaveHouseMessage.
  ///
  /// In tr, this message translates to:
  /// **'{house} evinden ayrılırsın ve ev bu telefondan silinir. Eski faturalarda adın görünmeye devam eder. Davet koduyla tekrar katılabilirsin.'**
  String leaveHouseMessage(String house);

  /// No description provided for @cannotLeaveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz ayrılamazsın'**
  String get cannotLeaveTitle;

  /// No description provided for @cannotLeaveIntro.
  ///
  /// In tr, this message translates to:
  /// **'Ayrılmadan önce bunların kapanması gerekiyor:'**
  String get cannotLeaveIntro;

  /// No description provided for @cannotLeaveOwes.
  ///
  /// In tr, this message translates to:
  /// **'Ev arkadaşlarına {amount} borcun var'**
  String cannotLeaveOwes(String amount);

  /// No description provided for @cannotLeaveOwed.
  ///
  /// In tr, this message translates to:
  /// **'Ev arkadaşlarının sana {amount} borcu var'**
  String cannotLeaveOwed(String amount);

  /// No description provided for @cannotLeaveUnpaid.
  ///
  /// In tr, this message translates to:
  /// **'{count} ödenmemiş faturada payın var'**
  String cannotLeaveUnpaid(int count);

  /// No description provided for @cannotLeaveMonthly.
  ///
  /// In tr, this message translates to:
  /// **'{count} aylık faturada payın var: önce tekrarını durdur'**
  String cannotLeaveMonthly(int count);

  /// No description provided for @okButton.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get okButton;

  /// No description provided for @signOutMessage.
  ///
  /// In tr, this message translates to:
  /// **'Bu telefondaki kopya silinir. Ev ve faturalar hesabında kalır, tekrar giriş yapınca geri gelir.'**
  String get signOutMessage;

  /// No description provided for @membersHint.
  ///
  /// In tr, this message translates to:
  /// **'Ev arkadaşların bu davet koduyla kendi telefonlarından katılır.'**
  String get membersHint;

  /// No description provided for @spendingSummaryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aylık harcama'**
  String get spendingSummaryTitle;

  /// No description provided for @spendingThisMonth.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay: {amount}'**
  String spendingThisMonth(String amount);

  /// No description provided for @spendingPreviousMonth.
  ///
  /// In tr, this message translates to:
  /// **'Önceki ay'**
  String get spendingPreviousMonth;

  /// No description provided for @spendingNextMonth.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki ay'**
  String get spendingNextMonth;

  /// No description provided for @spendingMonthTotal.
  ///
  /// In tr, this message translates to:
  /// **'Ayın toplamı'**
  String get spendingMonthTotal;

  /// No description provided for @spendingBillCount.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 fatura} other{{count} fatura}}'**
  String spendingBillCount(int count);

  /// No description provided for @choresTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ev işleri'**
  String get choresTitle;

  /// No description provided for @choreName.
  ///
  /// In tr, this message translates to:
  /// **'Görev adı'**
  String get choreName;

  /// No description provided for @choreAdd.
  ///
  /// In tr, this message translates to:
  /// **'Görev ekle'**
  String get choreAdd;

  /// No description provided for @choresEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz ev işi yok'**
  String get choresEmpty;

  /// No description provided for @choreThisWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta'**
  String get choreThisWeek;

  /// No description provided for @choreDone.
  ///
  /// In tr, this message translates to:
  /// **'Yapıldı'**
  String get choreDone;

  /// No description provided for @choreCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta tamamlandı'**
  String get choreCompleted;

  /// No description provided for @choreNoDuty.
  ///
  /// In tr, this message translates to:
  /// **'Görevli yok'**
  String get choreNoDuty;

  /// No description provided for @choreMemberLeft.
  ///
  /// In tr, this message translates to:
  /// **'evden ayrıldı'**
  String get choreMemberLeft;

  /// No description provided for @choreDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ev işi silinsin mi?'**
  String get choreDeleteTitle;

  /// No description provided for @choreDeleteMessage.
  ///
  /// In tr, this message translates to:
  /// **'Ev işi ve nöbet sırası herkes için silinir.'**
  String get choreDeleteMessage;

  /// No description provided for @spendingByCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategorilere göre'**
  String get spendingByCategory;

  /// No description provided for @spendingEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay fatura yok'**
  String get spendingEmptyTitle;

  /// No description provided for @spendingEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Son ödeme tarihi bu ayda olan faturalar burada toplanır.'**
  String get spendingEmptyMessage;

  /// No description provided for @billAllSharesPaid.
  ///
  /// In tr, this message translates to:
  /// **'Herkes payını ödedi'**
  String get billAllSharesPaid;

  /// No description provided for @iPaidRestButton.
  ///
  /// In tr, this message translates to:
  /// **'Kalanını ben ödedim'**
  String get iPaidRestButton;

  /// No description provided for @billPayHint.
  ///
  /// In tr, this message translates to:
  /// **'Faturanın tamamını sen ödediysen üstteki, sadece kendi payını ödediysen alttaki butona bas.'**
  String get billPayHint;

  /// No description provided for @settingsTheme.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageTurkish.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe'**
  String get settingsLanguageTurkish;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In tr, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
