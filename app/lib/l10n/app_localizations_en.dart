// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Öğrenci Evim';

  @override
  String get tabBills => 'Bills';

  @override
  String get tabBalances => 'Balances';

  @override
  String get tabChat => 'Chat';

  @override
  String get billsEmptyTitle => 'No bills yet';

  @override
  String get billsEmptyMessage =>
      'Rent and bills will be listed here: amount, due date and who paid.';

  @override
  String get balancesEmptyTitle => 'No debts';

  @override
  String get balancesEmptyMessage => 'Who owes whom will be shown here.';

  @override
  String get chatEmptyTitle => 'House chat';

  @override
  String get chatEmptyMessage => 'Write the first message to your housemates.';

  @override
  String get chatInputHint => 'Write a message';

  @override
  String get chatSendTooltip => 'Send';

  @override
  String get chatLoadErrorTitle => 'Messages could not be loaded';

  @override
  String get chatLoadErrorMessage => 'Please try again in a moment.';

  @override
  String billReminderTitle(String title) {
    return 'Due tomorrow: $title';
  }

  @override
  String get billReminderBody => 'Don\'t forget to pay it.';

  @override
  String get billReminderChannelName => 'Bill reminders';

  @override
  String get categoryRent => 'Rent';

  @override
  String get categoryElectricity => 'Electricity';

  @override
  String get categoryWater => 'Water';

  @override
  String get categoryGas => 'Gas';

  @override
  String get categoryInternet => 'Internet';

  @override
  String get categoryOther => 'Other';

  @override
  String get welcomeTitle => 'Welcome to Öğrenci Evim';

  @override
  String get welcomeMessage =>
      'Keep track of rent and bills together with your housemates. To start, create a new house or join one with an invite code.';

  @override
  String get createHouseButton => 'Create a house';

  @override
  String get joinHouseButton => 'Join with an invite code';

  @override
  String get createHouseTitle => 'Create a house';

  @override
  String get joinHouseTitle => 'Join a house';

  @override
  String get houseNameLabel => 'House name';

  @override
  String get houseNameHint => 'e.g. Avcılar House';

  @override
  String get yourNameLabel => 'Your name';

  @override
  String get inviteCodeLabel => 'Invite code';

  @override
  String get inviteCodeHint => 'e.g. K7Q2XM';

  @override
  String get fieldRequired => 'This field can\'t be empty';

  @override
  String get inviteCodeNotFound => 'No house has this code';

  @override
  String get genericError => 'Something went wrong, please try again.';

  @override
  String get houseCreatedTitle => 'House created';

  @override
  String get houseCreatedMessage => 'Your housemates can join with this code:';

  @override
  String get continueButton => 'Continue';

  @override
  String get copyInviteCode => 'Copy code';

  @override
  String get inviteCodeCopied => 'Invite code copied';

  @override
  String get shoppingTitle => 'Shopping list';

  @override
  String get shoppingItemName => 'Item name';

  @override
  String get shoppingAdd => 'Add item';

  @override
  String get shoppingClearBought => 'Clear bought items';

  @override
  String get shoppingEmpty => 'No shopping items yet';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsHouseSection => 'House';

  @override
  String get settingsMembersSection => 'Housemates';

  @override
  String get cancelButton => 'Cancel';

  @override
  String currentMemberLabel(String name) {
    return 'You: $name';
  }

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get addBillTitle => 'Add a bill';

  @override
  String get billTitleLabel => 'Title';

  @override
  String get billTitleHint => 'e.g. November electricity';

  @override
  String get billCategoryLabel => 'Category';

  @override
  String get billAmountLabel => 'Amount (₺)';

  @override
  String get billAmountHint => 'e.g. 1250.50';

  @override
  String get billDueDateLabel => 'Due date';

  @override
  String get repeatMonthlyLabel => 'Repeat every month';

  @override
  String get repeatMonthlyHint =>
      'When the due day has passed, next month\'s bill is added by itself';

  @override
  String billRepeatsMonthly(int day) {
    return 'Repeats every month on day $day';
  }

  @override
  String get stopRepeatingButton => 'Stop';

  @override
  String get stopRepeatingTitle => 'Stop repeating?';

  @override
  String get stopRepeatingMessage =>
      'This bill will no longer be added by itself in the coming months. Bills added before stay.';

  @override
  String get billSharedByLabel => 'Shared by';

  @override
  String get amountInvalid => 'Enter a valid amount';

  @override
  String get amountNotPositive => 'The amount must be more than zero';

  @override
  String get noMemberSelected => 'Choose at least one person';

  @override
  String get billSplitLabel => 'How to split';

  @override
  String get billSplitEqual => 'Equally';

  @override
  String get billSplitCustom => 'Custom amounts';

  @override
  String shareAmountsLeft(String amount) {
    return '$amount left to share';
  }

  @override
  String shareAmountsOver(String amount) {
    return 'The shares are $amount over the bill';
  }

  @override
  String shareAmountsMismatch(String sum, String total) {
    return 'The shares add up to $sum but the bill is $total';
  }

  @override
  String get saveButton => 'Save';

  @override
  String get billUnpaid => 'Not paid';

  @override
  String billPaidBy(String name) {
    return 'Paid by $name';
  }

  @override
  String get billOverdue => 'Overdue';

  @override
  String billDueOn(String date) {
    return 'Due: $date';
  }

  @override
  String get billDetailTitle => 'Bill';

  @override
  String get billSharesSection => 'Shares';

  @override
  String get shareStatusPayer => 'Paid the bill';

  @override
  String get shareStatusPaid => 'Paid their share';

  @override
  String get shareStatusOwes => 'Hasn\'t paid their share';

  @override
  String get shareStatusWaiting => 'Bill not paid yet';

  @override
  String get iPaidBillButton => 'I paid this bill';

  @override
  String get iPaidShareButton => 'I paid my share';

  @override
  String get editBillTitle => 'Edit bill';

  @override
  String get deleteBillTooltip => 'Delete bill';

  @override
  String get deleteBillTitle => 'Delete this bill?';

  @override
  String get deleteBillMessage =>
      'The bill and its shares are deleted for good.';

  @override
  String get deleteButton => 'Delete';

  @override
  String memberYou(String name) {
    return '$name (you)';
  }

  @override
  String get balanceYouOwe => 'You owe';

  @override
  String get balanceYouGet => 'You will get';

  @override
  String get balancesAllDebts => 'All debts in the house';

  @override
  String get balancesHowToSettle =>
      'A debt is settled with \"I paid my share\" on the bill.';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get registerTitle => 'Create an account';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signInButton => 'Sign in';

  @override
  String get registerButton => 'Sign up';

  @override
  String get switchToRegister => 'No account yet? Sign up';

  @override
  String get switchToSignIn => 'Already have an account? Sign in';

  @override
  String get authInvalidEmail => 'Enter a valid e-mail address';

  @override
  String get authWrongCredentials => 'Wrong e-mail or password';

  @override
  String get authEmailInUse => 'There is already an account with this e-mail';

  @override
  String get authWeakPassword => 'The password must be at least 6 characters';

  @override
  String get offlineError => 'This needs an internet connection';

  @override
  String get signOutButton => 'Sign out';

  @override
  String get leaveHouseButton => 'Leave the house';

  @override
  String get leaveHouseTitle => 'Leave the house?';

  @override
  String leaveHouseMessage(String house) {
    return 'You leave $house and the house is removed from this phone. Your name stays on old bills. You can join again with the invite code.';
  }

  @override
  String get cannotLeaveTitle => 'You can\'t leave yet';

  @override
  String get cannotLeaveIntro => 'Before leaving, these need to be settled:';

  @override
  String cannotLeaveOwes(String amount) {
    return 'You owe your housemates $amount';
  }

  @override
  String cannotLeaveOwed(String amount) {
    return 'Your housemates owe you $amount';
  }

  @override
  String cannotLeaveUnpaid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have a share in $count unpaid bills',
      one: 'You have a share in 1 unpaid bill',
    );
    return '$_temp0';
  }

  @override
  String cannotLeaveMonthly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You are in $count monthly bills: stop them repeating first',
      one: 'You are in 1 monthly bill: stop it repeating first',
    );
    return '$_temp0';
  }

  @override
  String get okButton => 'OK';

  @override
  String get signOutMessage =>
      'The copy on this phone is deleted. The house and bills stay with your account and come back when you sign in again.';

  @override
  String get membersHint =>
      'Your housemates join from their own phones with this invite code.';

  @override
  String get spendingSummaryTitle => 'Monthly spending';

  @override
  String spendingThisMonth(String amount) {
    return 'This month: $amount';
  }

  @override
  String get spendingPreviousMonth => 'Previous month';

  @override
  String get spendingNextMonth => 'Next month';

  @override
  String get spendingMonthTotal => 'Total for the month';

  @override
  String spendingBillCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return '$_temp0';
  }

  @override
  String get choresTitle => 'Chores';

  @override
  String get choreName => 'Chore name';

  @override
  String get choreAdd => 'Add chore';

  @override
  String get choresEmpty => 'No chores yet';

  @override
  String get choreThisWeek => 'This week';

  @override
  String get choreDone => 'Done';

  @override
  String get choreCompleted => 'Completed this week';

  @override
  String get choreNoDuty => 'No member assigned';

  @override
  String get choreMemberLeft => 'left the house';

  @override
  String get choreDeleteTitle => 'Delete this chore?';

  @override
  String get choreDeleteMessage =>
      'The chore and its rota are deleted for everyone.';

  @override
  String get spendingByCategory => 'By category';

  @override
  String get spendingEmptyTitle => 'No bills this month';

  @override
  String get spendingEmptyMessage =>
      'Bills due in this month are added up here.';

  @override
  String get billAllSharesPaid => 'Everyone paid their share';

  @override
  String get iPaidRestButton => 'I paid the rest';

  @override
  String get billPayHint =>
      'Paid the whole bill? Use the top button. Paid only your share? Use the one below.';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageTurkish => 'Türkçe';

  @override
  String get settingsLanguageEnglish => 'English';
}
