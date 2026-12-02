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
  String get chatEmptyMessage =>
      'You will be able to message your housemates here.';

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
  String get settingsTitle => 'Settings';

  @override
  String get settingsHouseSection => 'House';

  @override
  String get settingsMembersSection => 'Housemates';

  @override
  String get switchMemberHint =>
      'Choose who is using the app. In the prototype all housemates share one phone.';

  @override
  String get addMemberButton => 'Add a housemate';

  @override
  String get addButton => 'Add';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get leaveHouseButton => 'Leave the house on this phone';

  @override
  String get leaveHouseMessage =>
      'The house and its bills are not deleted. You can join again with the invite code.';

  @override
  String get leaveButton => 'Leave';

  @override
  String currentMemberLabel(String name) {
    return 'You: $name';
  }

  @override
  String get memberNameLabel => 'Housemate\'s name';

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
  String get billSharedByLabel => 'Shared by';

  @override
  String get amountInvalid => 'Enter a valid amount';

  @override
  String get amountNotPositive => 'The amount must be more than zero';

  @override
  String get noMemberSelected => 'Choose at least one person';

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
}
