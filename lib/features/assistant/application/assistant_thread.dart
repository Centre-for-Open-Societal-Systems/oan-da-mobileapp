import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../app/providers.dart';

class AssistantMessage {
  const AssistantMessage({required this.fromUser, required this.text});

  final bool fromUser;
  final String text;
}

class AssistantThread {
  const AssistantThread({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.messages,
    this.pinnedPreview,
  });

  final String id;
  final String title;
  final String dateLabel;
  final List<AssistantMessage> messages;

  /// List snippet for a saved chat. Cleared after the farmer sends a message.
  final String? pinnedPreview;

  String get preview {
    if (pinnedPreview != null) {
      return pinnedPreview!;
    }
    for (final AssistantMessage message in messages.reversed) {
      if (!message.fromUser) {
        return message.text;
      }
    }
    if (messages.isEmpty) {
      return '';
    }
    return messages.last.text;
  }

  AssistantThread append({
    required String question,
    required String reply,
    required String untitled,
  }) {
    return AssistantThread(
      id: id,
      title: title == untitled ? question : title,
      dateLabel: dateLabel,
      messages: <AssistantMessage>[
        ...messages,
        AssistantMessage(fromUser: true, text: question),
        AssistantMessage(fromUser: false, text: reply),
      ],
    );
  }
}

List<AssistantThread> assistantSeed(AppLocalizations l10n) {
  return <AssistantThread>[
    AssistantThread(
      id: 'teff',
      title: l10n.chatTeffTitle,
      dateLabel: l10n.chatTeffDate,
      pinnedPreview: l10n.chatTeffPreview,
      messages: <AssistantMessage>[
        AssistantMessage(fromUser: true, text: l10n.chatTeffQuestion1),
        AssistantMessage(fromUser: false, text: l10n.chatTeffAnswer1),
        AssistantMessage(fromUser: true, text: l10n.chatTeffQuestion2),
        AssistantMessage(fromUser: false, text: l10n.chatTeffAnswer2),
      ],
    ),
    AssistantThread(
      id: 'livestock',
      title: l10n.chatLivestockTitle,
      dateLabel: l10n.chatLivestockDate,
      pinnedPreview: l10n.chatLivestockPreview,
      messages: <AssistantMessage>[
        AssistantMessage(fromUser: true, text: l10n.chatLivestockQuestion1),
        AssistantMessage(fromUser: false, text: l10n.chatLivestockAnswer1),
        AssistantMessage(fromUser: true, text: l10n.chatLivestockQuestion2),
        AssistantMessage(fromUser: false, text: l10n.chatLivestockAnswer2),
      ],
    ),
    AssistantThread(
      id: 'soil',
      title: l10n.chatSoilTitle,
      dateLabel: l10n.chatSoilDate,
      pinnedPreview: l10n.chatSoilPreview,
      messages: <AssistantMessage>[
        AssistantMessage(fromUser: true, text: l10n.chatSoilQuestion1),
        AssistantMessage(fromUser: false, text: l10n.chatSoilAnswer1),
        AssistantMessage(fromUser: true, text: l10n.chatSoilQuestion2),
        AssistantMessage(fromUser: false, text: l10n.chatSoilAnswer2),
      ],
    ),
  ];
}

String assistantDateLabel(Locale locale, DateTime date) {
  const List<String> english = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  const List<String> amharic = <String>[
    'ጃንዩ',
    'ፌብሩ',
    'ማርች',
    'ኤፕሪ',
    'ሜይ',
    'ጁን',
    'ጁላይ',
    'ኦገስ',
    'ሴፕቴ',
    'ኦክቶ',
    'ኖቬም',
    'ዲሴም',
  ];
  final List<String> months = locale.languageCode == 'am' ? amharic : english;
  return '${months[date.month - 1]} ${date.day}';
}

/// Chats saved on this phone. Rebuilt when the language changes.
class AssistantThreads extends Notifier<List<AssistantThread>> {
  @override
  List<AssistantThread> build() {
    final Locale locale = ref.watch(appLocaleProvider);
    return assistantSeed(lookupAppLocalizations(locale));
  }

  String start({required String title, required String dateLabel}) {
    final String id = 'new-${DateTime.now().microsecondsSinceEpoch}';
    state = <AssistantThread>[
      AssistantThread(
        id: id,
        title: title,
        dateLabel: dateLabel,
        messages: const <AssistantMessage>[],
      ),
      ...state,
    ];
    return id;
  }

  void send({
    required String threadId,
    required String question,
    required String reply,
    required String untitled,
  }) {
    final String trimmed = question.trim();
    if (trimmed.isEmpty) {
      return;
    }
    state = <AssistantThread>[
      for (final AssistantThread thread in state)
        if (thread.id == threadId)
          thread.append(question: trimmed, reply: reply, untitled: untitled)
        else
          thread,
    ];
  }
}

final assistantThreadsProvider =
    NotifierProvider<AssistantThreads, List<AssistantThread>>(
      AssistantThreads.new,
    );
