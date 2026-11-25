import 'package:cheering/core/l10n/l10n.dart';

class Faq {
  Faq({required this.question, required this.answer});
  final String Function(AppLocalizations l10n) question;
  final String Function(AppLocalizations l10n) answer;
}

final List<Faq> faqs = [
  Faq(question: (l) => l.howDoIUpdateMy, answer: (l) => l.youCanAddOrEdit),
  Faq(
    question: (l) => l.howDoRefundsWork,
    answer: (l) => l.youCanReachOurSupport,
  ),
  Faq(
    question: (l) => l.whenDoPayoutsArrive,
    answer: (l) => l.payoutsAreProcessedInstantlyTo,
  ),
  Faq(
    question: (l) => l.howIsMyRatingCalculated,
    answer: (l) => l.yourRatingIsAnAverage,
  ),
  Faq(
    question: (l) => l.howDoIPauseMy,
    answer: (l) => l.youCanToggleStoreStatus,
  ),
];
