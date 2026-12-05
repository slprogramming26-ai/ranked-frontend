import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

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
    Locale('de'),
    Locale('en'),
  ];

  /// App-Name im Task-Switcher
  ///
  /// In de, this message translates to:
  /// **'ranked'**
  String get appTitle;

  /// Melde-Grund: Spam
  ///
  /// In de, this message translates to:
  /// **'Spam'**
  String get reportReasonSpam;

  /// Melde-Grund: Belästigung
  ///
  /// In de, this message translates to:
  /// **'Belästigung oder Mobbing'**
  String get reportReasonHarassment;

  /// Melde-Grund: unangemessener Inhalt
  ///
  /// In de, this message translates to:
  /// **'Unangemessener Inhalt'**
  String get reportReasonInappropriate;

  /// Melde-Grund: Falschinformation
  ///
  /// In de, this message translates to:
  /// **'Falschinformation'**
  String get reportReasonMisinformation;

  /// Melde-Grund: Sonstiges
  ///
  /// In de, this message translates to:
  /// **'Sonstiges'**
  String get reportReasonOther;

  /// Titel des Melde-Sheets für einen Post
  ///
  /// In de, this message translates to:
  /// **'Post melden'**
  String get reportTitlePost;

  /// Titel des Melde-Sheets für eine Story
  ///
  /// In de, this message translates to:
  /// **'Story melden'**
  String get reportTitleStory;

  /// Titel des Melde-Sheets für einen Kommentar
  ///
  /// In de, this message translates to:
  /// **'Kommentar melden'**
  String get reportTitleComment;

  /// Titel des Melde-Sheets für ein Profil
  ///
  /// In de, this message translates to:
  /// **'Profil melden'**
  String get reportTitleUser;

  /// Snackbar nach erfolgreichem Melden eines Posts
  ///
  /// In de, this message translates to:
  /// **'Danke! Der Post wird dir nicht mehr angezeigt.'**
  String get reportSuccessPost;

  /// Snackbar nach erfolgreichem Melden einer Story
  ///
  /// In de, this message translates to:
  /// **'Danke! Die Story wird dir nicht mehr angezeigt.'**
  String get reportSuccessStory;

  /// Snackbar nach erfolgreichem Melden eines Kommentars
  ///
  /// In de, this message translates to:
  /// **'Danke! Der Kommentar wird dir nicht mehr angezeigt.'**
  String get reportSuccessComment;

  /// Snackbar nach erfolgreichem Melden eines Profils
  ///
  /// In de, this message translates to:
  /// **'Danke! Wir schauen uns das an.'**
  String get reportSuccessUser;

  /// Snackbar bei 409: Post schon gemeldet
  ///
  /// In de, this message translates to:
  /// **'Du hast diesen Post bereits gemeldet.'**
  String get reportAlreadyPost;

  /// Snackbar bei 409: Story schon gemeldet
  ///
  /// In de, this message translates to:
  /// **'Du hast diese Story bereits gemeldet.'**
  String get reportAlreadyStory;

  /// Snackbar bei 409: Kommentar schon gemeldet
  ///
  /// In de, this message translates to:
  /// **'Du hast diesen Kommentar bereits gemeldet.'**
  String get reportAlreadyComment;

  /// Snackbar bei 409: Profil schon gemeldet
  ///
  /// In de, this message translates to:
  /// **'Du hast dieses Profil bereits gemeldet.'**
  String get reportAlreadyUser;

  /// Platzhalter im Details-Feld des Melde-Sheets
  ///
  /// In de, this message translates to:
  /// **'Was ist passiert? (optional)'**
  String get reportDetailsHint;

  /// Button im Melde-Sheet
  ///
  /// In de, this message translates to:
  /// **'Senden'**
  String get reportSend;

  /// Snackbar bei Netzwerk-/Serverfehler beim Melden
  ///
  /// In de, this message translates to:
  /// **'Melden fehlgeschlagen. Versuch es später erneut.'**
  String get reportFailed;

  /// Titel des Bestätigungs-Dialogs beim Löschen des eigenen Kommentars
  ///
  /// In de, this message translates to:
  /// **'Kommentar löschen?'**
  String get commentDeleteTitle;

  /// Text des Bestätigungs-Dialogs beim Löschen des eigenen Kommentars
  ///
  /// In de, this message translates to:
  /// **'Der Kommentar wird endgültig entfernt.'**
  String get commentDeleteMessage;

  /// Bestätigen-Button im Kommentar-Löschen-Dialog
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get commentDeleteConfirm;

  /// Snackbar, wenn das Löschen des eigenen Kommentars scheitert
  ///
  /// In de, this message translates to:
  /// **'Löschen fehlgeschlagen. Versuch es später erneut.'**
  String get commentDeleteFailed;

  /// Eintrag im ⋮-Menü eines fremden Profils
  ///
  /// In de, this message translates to:
  /// **'Melden'**
  String get profileMenuReport;

  /// Eintrag im ⋮-Menü eines fremden Profils, nur für Mods/Admins; öffnet den User-Detail-Screen
  ///
  /// In de, this message translates to:
  /// **'Moderation'**
  String get profileMenuModeration;

  /// Snackbar nach erfolgreichem Blockieren
  ///
  /// In de, this message translates to:
  /// **'{name} wurde blockiert.'**
  String profileBlocked(String name);

  /// Snackbar, wenn das Blockieren fehlschlägt
  ///
  /// In de, this message translates to:
  /// **'Blockieren fehlgeschlagen. Versuch es erneut.'**
  String get profileBlockFailed;

  /// Snackbar, wenn das Loeschen des eigenen Posts scheitert
  ///
  /// In de, this message translates to:
  /// **'Löschen fehlgeschlagen. Versuch es später erneut.'**
  String get postDeleteFailed;

  /// SnackBar in der Chatliste, wenn Gruppenerstellung fehlschlägt
  ///
  /// In de, this message translates to:
  /// **'Fehler beim Erstellen der Gruppe.'**
  String get messengerGroupCreateFailed;

  /// SnackBar in der Chatliste, wenn Gruppenbeitritt per Code fehlschlägt
  ///
  /// In de, this message translates to:
  /// **'Beitritt fehlgeschlagen. Ist der Code noch gültig?'**
  String get messengerJoinFailed;

  /// Dialog-Titel und Aktions-Label zum Gruppenbeitritt
  ///
  /// In de, this message translates to:
  /// **'Gruppe beitreten'**
  String get messengerJoinGroupTitle;

  /// Untertitel der Aktion Gruppe beitreten im Neue-Konversation-Sheet
  ///
  /// In de, this message translates to:
  /// **'Mit Einladungs-Code einsteigen'**
  String get messengerJoinGroupSubtitle;

  /// Hint im Beitritts-Dialog und Titel des Einladungs-Code-Dialogs
  ///
  /// In de, this message translates to:
  /// **'Einladungs-Code'**
  String get messengerInviteCodeHint;

  /// Abbrechen-Button in Dialogen im Messenger
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get messengerCancel;

  /// Beitreten-Button (Dialog und Einladungs-Card)
  ///
  /// In de, this message translates to:
  /// **'Beitreten'**
  String get messengerJoin;

  /// Titel des Aktions-Sheets und Tooltip des Stift-Buttons
  ///
  /// In de, this message translates to:
  /// **'Neue Konversation'**
  String get messengerNewConversation;

  /// Aktion und Titel der User-Suche für neuen Chat
  ///
  /// In de, this message translates to:
  /// **'Chat starten'**
  String get messengerStartChat;

  /// Untertitel der Aktion Chat starten
  ///
  /// In de, this message translates to:
  /// **'User per Name suchen'**
  String get messengerStartChatSubtitle;

  /// Aktion im Neue-Konversation-Sheet
  ///
  /// In de, this message translates to:
  /// **'Gruppe erstellen'**
  String get messengerCreateGroup;

  /// Untertitel der Aktion Gruppe erstellen
  ///
  /// In de, this message translates to:
  /// **'Neue Gruppe anlegen'**
  String get messengerCreateGroupSubtitle;

  /// AppBar-Titel der Chatliste
  ///
  /// In de, this message translates to:
  /// **'Kontakte'**
  String get messengerContactsTitle;

  /// Titel der Anfragen-Zeile in der Chatliste und der Anfragen-Seite
  ///
  /// In de, this message translates to:
  /// **'Anfragen'**
  String get messengerRequests;

  /// Untertitel einer Gruppe in der Chatliste
  ///
  /// In de, this message translates to:
  /// **'Gruppenchat'**
  String get messengerGroupChat;

  /// Untertitel eines DM-Chats in der Chatliste
  ///
  /// In de, this message translates to:
  /// **'Direktnachricht'**
  String get messengerDirectMessage;

  /// Leer-Zustand der Chatliste, Titel
  ///
  /// In de, this message translates to:
  /// **'Keine Konversationen'**
  String get messengerEmptyTitle;

  /// Leer-Zustand der Chatliste, Hinweis
  ///
  /// In de, this message translates to:
  /// **'Tipp auf das Stift-Symbol,\num einen Chat oder eine Gruppe zu starten.'**
  String get messengerEmptyHint;

  /// Hint im Suchfeld der User-Suche
  ///
  /// In de, this message translates to:
  /// **'Username suchen'**
  String get messengerSearchUsernameHint;

  /// Hinweis in der User-Suche
  ///
  /// In de, this message translates to:
  /// **'Mindestens 2 Zeichen eingeben'**
  String get messengerMinChars;

  /// Fehlerhinweis in der User-Suche
  ///
  /// In de, this message translates to:
  /// **'Etwas ist schiefgelaufen.'**
  String get messengerSomethingWrong;

  /// Leer-Zustand der User-Suche
  ///
  /// In de, this message translates to:
  /// **'Keine User gefunden'**
  String get messengerNoUsersFound;

  /// Untertitel einer Chat-Anfrage
  ///
  /// In de, this message translates to:
  /// **'Möchte dir schreiben'**
  String get chatRequestsWantsToWrite;

  /// Leer-Zustand der Anfragen-Seite, Titel
  ///
  /// In de, this message translates to:
  /// **'Alles erledigt'**
  String get chatRequestsEmptyTitle;

  /// Leer-Zustand der Anfragen-Seite, Hinweis
  ///
  /// In de, this message translates to:
  /// **'Keine offenen Chat-Anfragen.'**
  String get chatRequestsEmptyHint;

  /// Badge im Chat-Header und im Info-Sheet
  ///
  /// In de, this message translates to:
  /// **'Ende-zu-Ende verschlüsselt'**
  String get chatEncrypted;

  /// Vorschau-Card eines geteilten Posts, der nicht geladen werden kann
  ///
  /// In de, this message translates to:
  /// **'Post nicht verfügbar'**
  String get chatPostUnavailable;

  /// Fallback-Username in der Post-Vorschau
  ///
  /// In de, this message translates to:
  /// **'Unbekannt'**
  String get chatUnknownUser;

  /// Titel der Einladungs-Card im Chat
  ///
  /// In de, this message translates to:
  /// **'Gruppeneinladung'**
  String get chatGroupInvite;

  /// Code-Anzeige in der Einladungs-Card
  ///
  /// In de, this message translates to:
  /// **'Code {code}'**
  String chatInviteCode(int code);

  /// Button-Text der Einladungs-Card nach erfolgreichem Beitritt
  ///
  /// In de, this message translates to:
  /// **'Beigetreten'**
  String get chatJoined;

  /// Hint im Chat-Eingabefeld
  ///
  /// In de, this message translates to:
  /// **'Nachricht…'**
  String get chatMessageHint;

  /// Hinweis in der Anfrage-Leiste
  ///
  /// In de, this message translates to:
  /// **'Nimm die Anfrage an, um antworten zu können.'**
  String get chatAcceptToReply;

  /// Ablehnen-Button
  ///
  /// In de, this message translates to:
  /// **'Ablehnen'**
  String get chatDecline;

  /// Annehmen-Button der Anfrage-Leiste
  ///
  /// In de, this message translates to:
  /// **'Annehmen'**
  String get chatAccept;

  /// Titel des Ablehnen-Dialogs
  ///
  /// In de, this message translates to:
  /// **'Anfrage ablehnen?'**
  String get chatDeclineDialogTitle;

  /// Text des Ablehnen-Dialogs
  ///
  /// In de, this message translates to:
  /// **'Der Chat wird aus deiner Liste entfernt. Ohne Blockieren kann {username} dir aber erneut eine Anfrage schicken.'**
  String chatDeclineDialogBody(String username);

  /// Button im Ablehnen-Dialog
  ///
  /// In de, this message translates to:
  /// **'Ablehnen & blockieren'**
  String get chatDeclineAndBlock;

  /// Snackbar nach Ablehnen einer Chat-Anfrage (ohne Blockieren)
  ///
  /// In de, this message translates to:
  /// **'Anfrage abgelehnt.'**
  String get chatDeclined;

  /// Snackbar nach Ablehnen & Blockieren einer Chat-Anfrage
  ///
  /// In de, this message translates to:
  /// **'Anfrage abgelehnt und {name} blockiert.'**
  String chatDeclinedAndBlocked(String name);

  /// Snackbar: Anfrage lokal abgelehnt, aber das Blockieren am Server ging schief
  ///
  /// In de, this message translates to:
  /// **'Anfrage abgelehnt, Blockieren fehlgeschlagen.'**
  String get chatDeclinedBlockFailed;

  /// Leerer Chat, Titel
  ///
  /// In de, this message translates to:
  /// **'Sag Hallo! 👋'**
  String get chatEmptyTitle;

  /// Leerer Chat, Hinweis
  ///
  /// In de, this message translates to:
  /// **'Noch keine Nachrichten.\nSchreib die erste und brich das Eis.'**
  String get chatEmptyHint;

  /// Titel des Blockieren-Bestätigungsdialogs
  ///
  /// In de, this message translates to:
  /// **'{name} blockieren?'**
  String chatInfoBlockTitle(String name);

  /// Text des Blockieren-Bestätigungsdialogs
  ///
  /// In de, this message translates to:
  /// **'Ihr könnt einander keine Nachrichten mehr schreiben. Du kannst die Blockierung später wieder aufheben.'**
  String get chatInfoBlockMessage;

  /// Blockieren-Aktion und Bestätigungs-Button im Info-Sheet
  ///
  /// In de, this message translates to:
  /// **'Blockieren'**
  String get chatInfoBlock;

  /// Aktion im DM-Info-Sheet, wenn der Peer schon blockiert ist
  ///
  /// In de, this message translates to:
  /// **'Blockierung aufheben'**
  String get chatInfoUnblock;

  /// Aktion im DM-Info-Sheet
  ///
  /// In de, this message translates to:
  /// **'Profil öffnen'**
  String get chatInfoOpenProfile;

  /// Titel des Gruppe-verlassen-Dialogs
  ///
  /// In de, this message translates to:
  /// **'{name} verlassen?'**
  String chatInfoLeaveTitle(String name);

  /// Text des Gruppe-verlassen-Dialogs
  ///
  /// In de, this message translates to:
  /// **'Du bekommst keine neuen Nachrichten mehr aus dieser Gruppe. Mit einer Einladung kannst du jederzeit wieder beitreten.'**
  String get chatInfoLeaveMessage;

  /// Bestätigungs-Button im Gruppe-verlassen-Dialog
  ///
  /// In de, this message translates to:
  /// **'Verlassen'**
  String get chatInfoLeave;

  /// Überschrift der Mitgliederliste im Gruppen-Info-Sheet
  ///
  /// In de, this message translates to:
  /// **'Mitglieder'**
  String get chatInfoMembers;

  /// Aktion im Gruppen-Info-Sheet
  ///
  /// In de, this message translates to:
  /// **'Einladen'**
  String get chatInfoInvite;

  /// Aktion im Gruppen-Info-Sheet
  ///
  /// In de, this message translates to:
  /// **'Gruppe verlassen'**
  String get chatInfoLeaveGroup;

  /// Fehlerhinweis der Mitgliederliste
  ///
  /// In de, this message translates to:
  /// **'Mitglieder konnten nicht geladen werden.'**
  String get chatInfoMembersLoadFailed;

  /// Badge am eigenen Eintrag in der Mitgliederliste
  ///
  /// In de, this message translates to:
  /// **'Du'**
  String get chatInfoYou;

  /// Rollen-Badge in der Mitgliederliste: Gründer der Gruppe
  ///
  /// In de, this message translates to:
  /// **'Gründer'**
  String get chatInfoRoleCreator;

  /// Rollen-Badge in der Mitgliederliste: Admin
  ///
  /// In de, this message translates to:
  /// **'Admin'**
  String get chatInfoRoleAdmin;

  /// Mitglieder-Aktion: Mitglied zum Admin befördern
  ///
  /// In de, this message translates to:
  /// **'Zum Admin machen'**
  String get chatInfoMakeAdmin;

  /// Mitglieder-Aktion: Admin wieder zum Mitglied machen
  ///
  /// In de, this message translates to:
  /// **'Als Admin entfernen'**
  String get chatInfoRemoveAdmin;

  /// Mitglieder-Aktion: Gründer-Rolle an dieses Mitglied abgeben
  ///
  /// In de, this message translates to:
  /// **'Gruppe übergeben'**
  String get chatInfoTransfer;

  /// Mitglieder-Aktion: Mitglied rauswerfen
  ///
  /// In de, this message translates to:
  /// **'Aus Gruppe entfernen'**
  String get chatInfoKick;

  /// Titel des Rauswerfen-Dialogs
  ///
  /// In de, this message translates to:
  /// **'{name} entfernen?'**
  String chatInfoKickTitle(String name);

  /// Text des Rauswerfen-Dialogs
  ///
  /// In de, this message translates to:
  /// **'Die Person bekommt danach keine neuen Nachrichten mehr aus dieser Gruppe. Mit einer neuen Einladung kann sie wieder beitreten.'**
  String get chatInfoKickMessage;

  /// Bestätigen-Button im Rauswerfen-Dialog
  ///
  /// In de, this message translates to:
  /// **'Entfernen'**
  String get chatInfoKickConfirm;

  /// Titel des Übergeben-Dialogs
  ///
  /// In de, this message translates to:
  /// **'Gruppe an {name} übergeben?'**
  String chatInfoTransferTitle(String name);

  /// Text des Übergeben-Dialogs
  ///
  /// In de, this message translates to:
  /// **'{name} wird Gründer der Gruppe. Du bleibst als Admin dabei und kannst das nicht selbst rückgängig machen.'**
  String chatInfoTransferMessage(String name);

  /// Bestätigen-Button im Übergeben-Dialog
  ///
  /// In de, this message translates to:
  /// **'Übergeben'**
  String get chatInfoTransferConfirm;

  /// Snack nach erfolgreichem Befördern
  ///
  /// In de, this message translates to:
  /// **'{name} ist jetzt Admin.'**
  String chatInfoPromoted(String name);

  /// Snack nach erfolgreichem Degradieren
  ///
  /// In de, this message translates to:
  /// **'{name} ist kein Admin mehr.'**
  String chatInfoDemoted(String name);

  /// Snack nach erfolgreichem Rauswerfen
  ///
  /// In de, this message translates to:
  /// **'{name} wurde entfernt.'**
  String chatInfoKicked(String name);

  /// Snack nach erfolgreichem Übergeben
  ///
  /// In de, this message translates to:
  /// **'{name} ist jetzt Gründer.'**
  String chatInfoTransferred(String name);

  /// Snack bei 403/404 auf eine Mitglieder-Aktion (Ansicht war veraltet)
  ///
  /// In de, this message translates to:
  /// **'Das geht nicht mehr. Die Mitgliederliste wurde aktualisiert.'**
  String get chatInfoMemberActionOutdated;

  /// Snack bei sonstigem Fehler einer Mitglieder-Aktion
  ///
  /// In de, this message translates to:
  /// **'Hat nicht geklappt. Versuch es erneut.'**
  String get chatInfoMemberActionFailed;

  /// Hinweis im Einladungs-Code-Dialog
  ///
  /// In de, this message translates to:
  /// **'Nur für begrenzte Zeit gültig. Wer den Code eingibt, tritt der Gruppe bei.'**
  String get chatInfoInviteCodeNote;

  /// Button im Einladungs-Code-Dialog
  ///
  /// In de, this message translates to:
  /// **'Im Chat teilen'**
  String get chatInfoShareInChat;

  /// Button im Einladungs-Code-Dialog
  ///
  /// In de, this message translates to:
  /// **'Code kopieren'**
  String get chatInfoCopyCode;

  /// Großer Titel auf Welcome-Seite (Onboarding Schritt 1)
  ///
  /// In de, this message translates to:
  /// **'Willkommen im\nPulse'**
  String get onboardingWelcomeTitle;

  /// Untertitel auf Welcome-Seite
  ///
  /// In de, this message translates to:
  /// **'Posts, Stories und Chats mit deinen Leuten – so wie du es kennst.'**
  String get onboardingWelcomeSubtitle;

  /// Welcome-Seite: Hinweis unter der Feed-Bühne, dass Ranking/Voting optional sind
  ///
  /// In de, this message translates to:
  /// **'Ranking und Voting sind freiwillig. Pulse funktioniert auch komplett ohne.'**
  String get onboardingWelcomeOptional;

  /// Welcome-Seite: Pille über dem Ranking-Block
  ///
  /// In de, this message translates to:
  /// **'RANKING · TÄGLICH'**
  String get onboardingWelcomeRankingLabel;

  /// Welcome-Seite: eine Zeile unter der Ranking-Pille
  ///
  /// In de, this message translates to:
  /// **'Du bewertest jeden Tag eine fremde Person.'**
  String get onboardingWelcomeRankingIntro;

  /// Welcome-Seite: Pille über dem Voting-Block
  ///
  /// In de, this message translates to:
  /// **'VOTING · 7 TAGE'**
  String get onboardingWelcomeVotingLabel;

  /// Welcome-Seite: eine Zeile unter der Voting-Pille
  ///
  /// In de, this message translates to:
  /// **'Deine Follower bewerten deine Posts.'**
  String get onboardingWelcomeVotingIntro;

  /// Welcome-Seite: Titel unter der Voting-Bühne
  ///
  /// In de, this message translates to:
  /// **'Deine Follower voten'**
  String get onboardingWelcomeVotingTitle;

  /// Welcome-Seite: Zeile unter der Voting-Bühne
  ///
  /// In de, this message translates to:
  /// **'Gedrückt halten füllt das Herz – jeder Post 7 Tage lang.'**
  String get onboardingWelcomeVotingText;

  /// Welcome-Seite: Abgrenzungs-Karte unten, Zeile Ranking
  ///
  /// In de, this message translates to:
  /// **'Ranking: Du bewertest andere.'**
  String get onboardingWelcomeCompareRanking;

  /// Welcome-Seite: Abgrenzungs-Karte unten, Zeile Voting
  ///
  /// In de, this message translates to:
  /// **'Voting: Andere bewerten deine Posts.'**
  String get onboardingWelcomeCompareVoting;

  /// Welcome-Seite: Screenreader-Label für den wippenden Pfeil
  ///
  /// In de, this message translates to:
  /// **'Nach unten scrollen'**
  String get onboardingWelcomeScrollHint;

  /// Titel auf Vibe-Seite (Schritt 2)
  ///
  /// In de, this message translates to:
  /// **'Was ist dein Vibe?'**
  String get onboardingVibeTitle;

  /// Untertitel auf Vibe-Seite
  ///
  /// In de, this message translates to:
  /// **'Wähle bis zu 2 Pulse-Faktoren, die deinen Alltag ausmachen – oder gar keinen. Teile nur, was du teilen willst.'**
  String get onboardingVibeSubtitle;

  /// Titel auf About-Me-Seite (Schritt 3)
  ///
  /// In de, this message translates to:
  /// **'Dein digitaler Pulse'**
  String get onboardingAboutMeTitle;

  /// Untertitel auf About-Me-Seite
  ///
  /// In de, this message translates to:
  /// **'Lass andere deine Energie spüren. Das ist dein persönlicher Freundebuch-Eintrag.'**
  String get onboardingAboutMeSubtitle;

  /// Label über dem Bio-Textarea
  ///
  /// In de, this message translates to:
  /// **'DEINE STORY'**
  String get onboardingAboutMeStoryLabel;

  /// Placeholder-Text im Bio-Textarea
  ///
  /// In de, this message translates to:
  /// **'Erzähl von dir, deinen Zielen oder was dich besonders macht ...'**
  String get onboardingAboutMeBioHint;

  /// Titel auf Age-Seite (Schritt 4)
  ///
  /// In de, this message translates to:
  /// **'Ein letzter Check'**
  String get onboardingAgeTitle;

  /// Untertitel auf Age-Seite
  ///
  /// In de, this message translates to:
  /// **'Wie alt bist du? Wir fragen das nur einmal – dein Alter wird nie gespeichert.'**
  String get onboardingAgeSubtitle;

  /// Warnung wenn User unter 16 ist
  ///
  /// In de, this message translates to:
  /// **'Ranked ist ab 16. Wir freuen uns, dich in ein paar Jahren wiederzusehen!'**
  String get onboardingAgeWarning;

  /// Anfang des Titels auf Credentials-Seite (Schritt 5) - "Pulse" wird pink gefärbt und separat hinzugefügt
  ///
  /// In de, this message translates to:
  /// **'Werde Teil vom'**
  String get onboardingCredentialsTitle;

  /// Untertitel auf Credentials-Seite
  ///
  /// In de, this message translates to:
  /// **'Letzter Schritt – wähle deine Login-Daten und dein Profil geht live.'**
  String get onboardingCredentialsSubtitle;

  /// Platzhalter im Email-Feld (Credentials)
  ///
  /// In de, this message translates to:
  /// **'E-Mail-Adresse'**
  String get onboardingCredentialsEmailHint;

  /// Platzhalter im Username-Feld
  ///
  /// In de, this message translates to:
  /// **'Username'**
  String get onboardingCredentialsUsernameHint;

  /// Platzhalter im Password-Feld
  ///
  /// In de, this message translates to:
  /// **'Passwort'**
  String get onboardingCredentialsPasswordHint;

  /// Regel-Zeile unter dem Passwortfeld der Registrierung
  ///
  /// In de, this message translates to:
  /// **'Mindestens {min} Zeichen'**
  String onboardingCredentialsPasswordMin(int min);

  /// Regel-Zeile, wenn das Passwort zu lang ist
  ///
  /// In de, this message translates to:
  /// **'Höchstens {max} Zeichen'**
  String onboardingCredentialsPasswordMax(int max);

  /// Rechtlicher Text am Ende der Credentials-Seite
  ///
  /// In de, this message translates to:
  /// **'Mit der Registrierung stimmst du unseren Community-Richtlinien zu'**
  String get onboardingCredentialsLegal;

  /// Button-Text zum nächsten Schritt
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get onboardingNextButton;

  /// Button-Text zum Konto erstellen (finaler Schritt)
  ///
  /// In de, this message translates to:
  /// **'Account erstellen'**
  String get onboardingCreateButton;

  /// Fortschrittsanzeige im Header
  ///
  /// In de, this message translates to:
  /// **'Schritt {current} von {total}'**
  String onboardingStepProgress(int current, int total);

  /// Titel im Loading-Overlay während Kontoerstellung
  ///
  /// In de, this message translates to:
  /// **'Dein Account wird eingerichtet'**
  String get onboardingLoadingSetup;

  /// Lade-Nachricht 1
  ///
  /// In de, this message translates to:
  /// **'Account wird erstellt ...'**
  String get onboardingLoadingCreating;

  /// Lade-Nachricht 2
  ///
  /// In de, this message translates to:
  /// **'Du wirst angemeldet ...'**
  String get onboardingLoadingSigning;

  /// Lade-Nachricht 3
  ///
  /// In de, this message translates to:
  /// **'Deine Chats werden gesichert ...'**
  String get onboardingLoadingSecuring;

  /// Lade-Nachricht 4
  ///
  /// In de, this message translates to:
  /// **'Dein Foto wird hochgeladen ...'**
  String get onboardingLoadingUploading;

  /// Lade-Nachricht 5
  ///
  /// In de, this message translates to:
  /// **'Fast geschafft ...'**
  String get onboardingLoadingAlmost;

  /// Fehler-Snackbar wenn Bild-Verarbeitung fehlschlägt
  ///
  /// In de, this message translates to:
  /// **'Dein Profilbild konnte nicht verarbeitet werden — du kannst es später im Profil nachtragen.'**
  String get onboardingImageProcessError;

  /// Fehler-Meldung wenn Auto-Login nach Registrierung fehlschlägt
  ///
  /// In de, this message translates to:
  /// **'Dein Konto wurde erstellt, aber der automatische Login hat nicht geklappt. Bitte melde dich auf der Login-Seite an.'**
  String get onboardingLoginFailedAuto;

  /// Begrüßung auf Login-Seite
  ///
  /// In de, this message translates to:
  /// **'Willkommen zurück'**
  String get loginWelcome;

  /// Untertitel auf Login-Seite
  ///
  /// In de, this message translates to:
  /// **'Der Pulse wartet auf dich.'**
  String get loginSubtitle;

  /// Label für Email-Feld auf Login-Seite
  ///
  /// In de, this message translates to:
  /// **'E-Mail-Adresse'**
  String get loginEmailLabel;

  /// Label für Password-Feld auf Login-Seite
  ///
  /// In de, this message translates to:
  /// **'Passwort'**
  String get loginPasswordLabel;

  /// Link zum Passwort zurücksetzen
  ///
  /// In de, this message translates to:
  /// **'Passwort vergessen?'**
  String get loginForgotPassword;

  /// Hauptbutton auf Login-Seite
  ///
  /// In de, this message translates to:
  /// **'Zum Feed einloggen'**
  String get loginButton;

  /// Text für Sign-Up-Link am Ende von Login-Seite
  ///
  /// In de, this message translates to:
  /// **'Neu bei Ranked?'**
  String get loginNoAccount;

  /// Link zu Onboarding auf Login-Seite
  ///
  /// In de, this message translates to:
  /// **'Registrieren'**
  String get loginSignUp;

  /// Fehler-Meldung bei fehlgeschlagenem Login
  ///
  /// In de, this message translates to:
  /// **'Ungültige E-Mail oder Passwort'**
  String get loginInvalidCredentials;

  /// Fehler-Meldung wenn User Key-Setup abbricht
  ///
  /// In de, this message translates to:
  /// **'Anmeldung abgebrochen.'**
  String get loginAborted;

  /// Fehler-Meldung bei Netzwerk/Server-Fehler beim Login
  ///
  /// In de, this message translates to:
  /// **'Verbindung zum Server fehlgeschlagen. Bitte versuche es nochmal.'**
  String get loginServerError;

  /// Titel der Kommentar-Section im Bottom-Sheet
  ///
  /// In de, this message translates to:
  /// **'Kommentare'**
  String get postCommentSectionTitle;

  /// Fehlermeldung, wenn Kommentare nicht geladen werden können
  ///
  /// In de, this message translates to:
  /// **'Kommentare konnten nicht geladen werden'**
  String get postCommentsLoadError;

  /// Nachricht, wenn noch keine Kommentare vorhanden sind
  ///
  /// In de, this message translates to:
  /// **'Sei der Erste, um zu pulsieren!'**
  String get postBeFirstToPulse;

  /// Platzhalter im Kommentar-Eingabefeld
  ///
  /// In de, this message translates to:
  /// **'Schreib einen Kommentar …'**
  String get postCommentHint;

  /// Button-Text zum Bearbeiten des eigenen Posts
  ///
  /// In de, this message translates to:
  /// **'Post bearbeiten'**
  String get postEditButton;

  /// Button-Text zum Löschen des eigenen Posts
  ///
  /// In de, this message translates to:
  /// **'Post löschen'**
  String get postDeleteButton;

  /// Button-Text zum Melden eines fremden Posts
  ///
  /// In de, this message translates to:
  /// **'Post melden'**
  String get postReportButton;

  /// Fehlermeldung, wenn der Messenger nicht verbunden ist
  ///
  /// In de, this message translates to:
  /// **'Messenger nicht bereit — bitte kurz warten und erneut versuchen.'**
  String get shareMessengerNotReady;

  /// Titel des Share-Sheets
  ///
  /// In de, this message translates to:
  /// **'Teilen'**
  String get shareSheetTitle;

  /// Nachricht, wenn der Benutzer noch keine Chats hat
  ///
  /// In de, this message translates to:
  /// **'Noch keine Chats zum Teilen.'**
  String get shareNoChats;

  /// Button zum Kopieren des Post-Links
  ///
  /// In de, this message translates to:
  /// **'Link kopieren'**
  String get shareCopyLink;

  /// Bestätigung, dass der Link kopiert wurde
  ///
  /// In de, this message translates to:
  /// **'Link kopiert'**
  String get shareLinkCopied;

  /// Bestätigung nach dem Versenden eines Posts
  ///
  /// In de, this message translates to:
  /// **'An {username} gesendet!'**
  String shareSentTo(String username);

  /// Fehlermeldung, wenn der Ort nicht gespeichert werden kann
  ///
  /// In de, this message translates to:
  /// **'Ort konnte nicht gespeichert werden'**
  String get feedLocationSaveError;

  /// Label für den globalen Feed
  ///
  /// In de, this message translates to:
  /// **'Für dich'**
  String get feedForYou;

  /// Label für den lokalen Feed
  ///
  /// In de, this message translates to:
  /// **'Lokal'**
  String get feedLocal;

  /// Überschrift im Empty-State, wenn der Benutzer keinen Ort hat
  ///
  /// In de, this message translates to:
  /// **'Kein Ort gesetzt'**
  String get feedNoLocationTitle;

  /// Überschrift im Empty-State, wenn keine Posts vorhanden sind
  ///
  /// In de, this message translates to:
  /// **'Noch nichts los hier'**
  String get feedNoPostsTitle;

  /// Hinweis im Empty-State, wenn der Benutzer keinen Ort gesetzt hat
  ///
  /// In de, this message translates to:
  /// **'Wähle deinen Ort, um Posts aus deiner Umgebung zu sehen.'**
  String get feedChooseLocationHint;

  /// Hinweis im Empty-State, wenn keine Posts am Ort vorhanden sind
  ///
  /// In de, this message translates to:
  /// **'An deinem Ort wurde noch nichts gepostet — sei die/der Erste!'**
  String get feedNoPostsHint;

  /// Button zum Auswählen eines Ortes
  ///
  /// In de, this message translates to:
  /// **'Ort wählen'**
  String get feedChooseLocation;

  /// Label für den Button zum Erstellen einer Story
  ///
  /// In de, this message translates to:
  /// **'Dein Pulse'**
  String get storyRowYourPulse;

  /// Titel der Create-Post-Screen
  ///
  /// In de, this message translates to:
  /// **'Neuer Post'**
  String get createPostTitle;

  /// Create-Post: Absende-Pille in der AppBar
  ///
  /// In de, this message translates to:
  /// **'Posten'**
  String get createPostSubmit;

  /// Create-Post: Hint im Titel-Feld
  ///
  /// In de, this message translates to:
  /// **'Titel'**
  String get createPostTitleHint;

  /// Create-Post: Hint im Text-Feld
  ///
  /// In de, this message translates to:
  /// **'Was gibt\'s Neues?'**
  String get createPostContentHint;

  /// Create-Post: Label der Galerie-Pille unter dem Text
  ///
  /// In de, this message translates to:
  /// **'Galerie'**
  String get createPostGallery;

  /// Create-Post: Label der Kamera-Pille unter dem Text
  ///
  /// In de, this message translates to:
  /// **'Kamera'**
  String get createPostCamera;

  /// Create-Post: Accessibility-Label X am Bild
  ///
  /// In de, this message translates to:
  /// **'Bild entfernen'**
  String get createPostRemoveImage;

  /// Create-Post: Ueberschrift Kategorie-Chips
  ///
  /// In de, this message translates to:
  /// **'Kategorie'**
  String get createPostCategory;

  /// Create-Post: Kategorie-Chip (Backend-ID productivity)
  ///
  /// In de, this message translates to:
  /// **'Produktivität'**
  String get createPostCategoryProductivity;

  /// Create-Post: Kategorie-Chip (Backend-ID creativity)
  ///
  /// In de, this message translates to:
  /// **'Kreativität'**
  String get createPostCategoryCreativity;

  /// Create-Post: Kategorie-Chip (Backend-ID engagement)
  ///
  /// In de, this message translates to:
  /// **'Engagement'**
  String get createPostCategoryEngagement;

  /// Create-Post: Standort-Untertitel bei Override
  ///
  /// In de, this message translates to:
  /// **'Nur für diesen Post'**
  String get createPostLocationOnlyThisPost;

  /// Create-Post: Standort-Untertitel beim Heimatort
  ///
  /// In de, this message translates to:
  /// **'Dein Standort'**
  String get createPostLocationYours;

  /// Create-Post: Standort-Untertitel ohne Ort
  ///
  /// In de, this message translates to:
  /// **'Optional hinzufügen'**
  String get createPostLocationAdd;

  /// Create-Post: Standort-Titel ohne Ort
  ///
  /// In de, this message translates to:
  /// **'Kein Standort'**
  String get createPostLocationNone;

  /// Create-Post: Tooltip X am Standort-Override
  ///
  /// In de, this message translates to:
  /// **'Zurück zu deinem Standort'**
  String get createPostLocationReset;

  /// Create-Post: Titel im Lade-Dialog beim Posten
  ///
  /// In de, this message translates to:
  /// **'Dein Post geht raus'**
  String get createPostSendingTitle;

  /// Create-Post: Lade-Dialog Nachricht 1
  ///
  /// In de, this message translates to:
  /// **'Bild wird hochgeladen...'**
  String get createPostSendingUpload;

  /// Create-Post: Lade-Dialog Nachricht 2
  ///
  /// In de, this message translates to:
  /// **'Post wird erstellt...'**
  String get createPostSendingCreate;

  /// Create-Post: Lade-Dialog Nachricht 3
  ///
  /// In de, this message translates to:
  /// **'Gleich geschafft...'**
  String get createPostSendingAlmost;

  /// Titel des Location-Picker-Sheets
  ///
  /// In de, this message translates to:
  /// **'Ort wählen'**
  String get locationPickerTitle;

  /// Platzhalter im Location-Search-Feld
  ///
  /// In de, this message translates to:
  /// **'Stadt suchen …'**
  String get locationSearchHint;

  /// Hinweis am Anfang des Location-Pickers
  ///
  /// In de, this message translates to:
  /// **'Tippe, um deine Stadt zu suchen'**
  String get locationSearchStartHint;

  /// Nachricht, wenn bei der Ortssuche keine Ergebnisse gefunden werden
  ///
  /// In de, this message translates to:
  /// **'Keinen Ort gefunden — probier eine andere Schreibweise'**
  String get locationNotFound;

  /// Titel des Ranking Opt-In Screens
  ///
  /// In de, this message translates to:
  /// **'MACH MIT BEIM\nRANKING'**
  String get rankingOptinTitle;

  /// Ranking Opt-In: Unterzeile im Einstieg, kuendigt die 3 Abschnitte an
  ///
  /// In de, this message translates to:
  /// **'Bewerten. Bewertet werden. Aufsteigen.'**
  String get rankingOptinSubtitle;

  /// Ranking Opt-In, Schritt 1 (Titel): man bewertet taeglich die Posts einer zugelosten Person
  ///
  /// In de, this message translates to:
  /// **'Bewerte täglich eine Person'**
  String get rankingOptinStep1Title;

  /// Ranking Opt-In, Schritt 1 (Text). LIKE/NOPE = gleiche Woerter wie im Tagesranking
  ///
  /// In de, this message translates to:
  /// **'Like oder Nope – Post für Post.'**
  String get rankingOptinStep1Text;

  /// Ranking Opt-In, Schritt 2 (Titel)
  ///
  /// In de, this message translates to:
  /// **'Werde selbst bewertet'**
  String get rankingOptinStep2Title;

  /// Ranking Opt-In, Schritt 2 (Text), ersetzt den frueheren Kategorie-Hinweis (gleiche Woerter wie die Chips in Create-Post)
  ///
  /// In de, this message translates to:
  /// **'Jedes Like bringt dir Punkte.'**
  String get rankingOptinStep2Text;

  /// Ranking Opt-In, Schritt 3 (Titel)
  ///
  /// In de, this message translates to:
  /// **'Steig auf'**
  String get rankingOptinStep3Title;

  /// Ranking Opt-In, Schritt 3 (Text)
  ///
  /// In de, this message translates to:
  /// **'Jeden Tag ein neues Leaderboard – dazu XP und Ligen.'**
  String get rankingOptinStep3Text;

  /// Ranking Opt-In: dezenter Hinweis unter dem Button, grenzt Tagesranking vom Profil-Ranking ab
  ///
  /// In de, this message translates to:
  /// **'Voting für deine Posts? Das stellst du beim Posten ein.'**
  String get rankingOptinProfileHint;

  /// Chip auf dem Mini-Post in der Voting-Animation: so lange läuft ein Voting
  ///
  /// In de, this message translates to:
  /// **'7 TAGE'**
  String get votingStageDays;

  /// VotingExplainerSheet: Titel
  ///
  /// In de, this message translates to:
  /// **'So funktioniert Voting'**
  String get votingExplainerTitle;

  /// VotingExplainerSheet: Zeile 1 (wie kommt ein Post rein)
  ///
  /// In de, this message translates to:
  /// **'Stell beim Posten einen Post ins Voting – einen pro Tag.'**
  String get votingExplainerStep1;

  /// VotingExplainerSheet: Zeile 2 (wie wird bewertet)
  ///
  /// In de, this message translates to:
  /// **'Deine Follower halten gedrückt und füllen damit das ♥.'**
  String get votingExplainerStep2;

  /// VotingExplainerSheet: Zeile 3 (wie lange)
  ///
  /// In de, this message translates to:
  /// **'Nach 7 Tagen ist Schluss – das Ergebnis bleibt in deinem Profil.'**
  String get votingExplainerStep3;

  /// VotingExplainerSheet: Überschrift der Abgrenzungs-Box
  ///
  /// In de, this message translates to:
  /// **'Anders als das Ranking'**
  String get votingExplainerDiffTitle;

  /// VotingExplainerSheet: Text der Abgrenzungs-Box
  ///
  /// In de, this message translates to:
  /// **'Beim Ranking bewertest du jeden Tag eine fremde Person. Beim Voting bewerten deine Follower deine Posts.'**
  String get votingExplainerDiffText;

  /// VotingExplainerSheet: Button zum Schließen
  ///
  /// In de, this message translates to:
  /// **'Verstanden'**
  String get votingExplainerOk;

  /// Tooltip/Screenreader für das ⓘ neben Voting
  ///
  /// In de, this message translates to:
  /// **'Was ist Voting?'**
  String get votingInfoTooltip;

  /// Button zum Aktivieren des Rankings
  ///
  /// In de, this message translates to:
  /// **'AKTIVIEREN'**
  String get rankingOptinButton;

  /// Header für persönliche Ranking-Statistiken
  ///
  /// In de, this message translates to:
  /// **'DEINE STATS'**
  String get rankingStatsHeader;

  /// Label für heute erhaltene Punkte in Bento Card
  ///
  /// In de, this message translates to:
  /// **'PUNKTE HEUTE'**
  String get rankingPointsToday;

  /// Label für Streak-Zähler in Bento Card
  ///
  /// In de, this message translates to:
  /// **'DEIN STREAK'**
  String get rankingStreakLabel;

  /// Label über dem Nutzernamen beim Swipen
  ///
  /// In de, this message translates to:
  /// **'DU BEWERTEST'**
  String get rankingEvaluatingLabel;

  /// Badge-Text in der Leaderboard-Zeile des Nutzers
  ///
  /// In de, this message translates to:
  /// **'DU'**
  String get rankingYourBadge;

  /// Headline wenn der Nutzer heute noch keine Punkte hat
  ///
  /// In de, this message translates to:
  /// **'Noch keine Punkte heute'**
  String get rankingNoPointsHeadline;

  /// Subline wenn der Nutzer heute noch keine Punkte hat
  ///
  /// In de, this message translates to:
  /// **'Poste, um bewertet zu werden'**
  String get rankingNoPointsSubline;

  /// Headline wenn der Nutzer Platz 1 hat
  ///
  /// In de, this message translates to:
  /// **'Du führst heute!'**
  String get rankingLeadingHeadline;

  /// Subline wenn der Nutzer Platz 1 hat
  ///
  /// In de, this message translates to:
  /// **'Verteidge deinen Platz'**
  String get rankingLeadingSubline;

  /// Headline wenn der Nutzer einen anderen Platz hat
  ///
  /// In de, this message translates to:
  /// **'Platz #{rank}'**
  String rankingMyRank(int rank);

  /// Empty state wenn noch keine Leaderboard-Einträge vorhanden sind
  ///
  /// In de, this message translates to:
  /// **'Noch keine Rankings heute'**
  String get rankingEmptyLeaderboard;

  /// Button label wenn der Nutzer bereits heute gerankt hat
  ///
  /// In de, this message translates to:
  /// **'HEUTE SCHON GEWERTET'**
  String get rankingAlreadyRankedButton;

  /// Button zum Starten einer Ranking-Session
  ///
  /// In de, this message translates to:
  /// **'FINDE DEINEN RANKING-PARTNER'**
  String get rankingGetPartnerButton;

  /// Empty state wenn keine Teilnehmer zum Bewerten vorhanden sind
  ///
  /// In de, this message translates to:
  /// **'Aktuell keine Teilnehmer zum Bewerten verfügbar.'**
  String get rankingNoParticipants;

  /// Label für Like-Swipe Aktion
  ///
  /// In de, this message translates to:
  /// **'LIKE'**
  String get rankingSwipeLike;

  /// Label für Nope-Swipe Aktion
  ///
  /// In de, this message translates to:
  /// **'NOPE'**
  String get rankingSwipeNope;

  /// Label auf dem Result Screen nach dem Swipen
  ///
  /// In de, this message translates to:
  /// **'PUNKTE VERGEBEN'**
  String get rankingResultLabel;

  /// Button zum Schließen des Result Screens
  ///
  /// In de, this message translates to:
  /// **'FERTIG'**
  String get rankingResultDone;

  /// Error Headline wenn der Nutzer bereits heute gewertet hat
  ///
  /// In de, this message translates to:
  /// **'BEREITS\nGEWERTET'**
  String get rankingAlreadyVotedHeadline;

  /// Error Headline für allgemeine Fehler
  ///
  /// In de, this message translates to:
  /// **'FEHLER'**
  String get rankingErrorHeadline;

  /// Error Message wenn der Nutzer bereits heute gewertet hat
  ///
  /// In de, this message translates to:
  /// **'Du hast heute schon abgestimmt.\nMorgen bist du wieder dran!'**
  String get rankingAlreadyVotedMessage;

  /// Standard Error Message für Fehler beim Ranking
  ///
  /// In de, this message translates to:
  /// **'Etwas ist schiefgelaufen. Versuch es später nochmal.'**
  String get rankingErrorMessage;

  /// Button zum Zurückgehen vom Error Screen
  ///
  /// In de, this message translates to:
  /// **'ZURÜCK'**
  String get rankingBackButton;

  /// Headline wenn my_target sagt: heute kein Ranking mehr (abgeschlossen oder keine Neuziehung)
  ///
  /// In de, this message translates to:
  /// **'FÜR HEUTE\nFERTIG'**
  String get rankingLimitReachedHeadline;

  /// Text wenn my_target sagt: heute kein Ranking mehr (abgeschlossen oder keine Neuziehung)
  ///
  /// In de, this message translates to:
  /// **'Heute ist kein weiteres Ranking möglich.\nMorgen bist du wieder dran!'**
  String get rankingLimitReachedMessage;

  /// Text wenn my_target den Server nicht erreicht
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung zum Server. Prüf dein Internet und versuch es nochmal.'**
  String get rankingOfflineMessage;

  /// Button zum erneuten Laden des Ranking-Targets
  ///
  /// In de, this message translates to:
  /// **'ERNEUT VERSUCHEN'**
  String get rankingRetryButton;

  /// Snackbar: swipe_session 404, Target inzwischen gemeldet/geblockt/gesperrt -> neues Target wird geladen
  ///
  /// In de, this message translates to:
  /// **'Dieses Ranking ist nicht mehr verfügbar, wir laden ein neues.'**
  String get rankingTargetGone;

  /// Empty state in activity section of profile
  ///
  /// In de, this message translates to:
  /// **'Noch keine Aktivität — sobald dich jemand bewertet, steht es hier.'**
  String get profileNoActivity;

  /// Activity item title for rating
  ///
  /// In de, this message translates to:
  /// **'Du wurdest bewertet'**
  String get profileActivityRated;

  /// Default activity item title
  ///
  /// In de, this message translates to:
  /// **'Neue Aktivität'**
  String get profileActivityDefault;

  /// Activity subtitle showing points earned
  ///
  /// In de, this message translates to:
  /// **'+{points} Punkte von der Community erhalten'**
  String profileActivityRatedSubtitle(int points);

  /// Message when user reaches max league
  ///
  /// In de, this message translates to:
  /// **'Höchste Liga erreicht'**
  String get profileLeagueMaxReached;

  /// League progress message with XP remaining
  ///
  /// In de, this message translates to:
  /// **'Noch {xp} XP bis {next}'**
  String profileLeagueProgress(int xp, String next);

  /// Follow button text
  ///
  /// In de, this message translates to:
  /// **'Folgen'**
  String get profileFollow;

  /// Following button text
  ///
  /// In de, this message translates to:
  /// **'Gefolgt'**
  String get profileFollowing;

  /// Settings screen title
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settingsTitle;

  /// Appearance section label in settings
  ///
  /// In de, this message translates to:
  /// **'DARSTELLUNG'**
  String get settingsSectionAppearance;

  /// Dark mode setting title
  ///
  /// In de, this message translates to:
  /// **'Dark Mode'**
  String get settingsDarkMode;

  /// Dark mode setting subtitle
  ///
  /// In de, this message translates to:
  /// **'Dunkles Erscheinungsbild'**
  String get settingsDarkModeSubtitle;

  /// Language setting title + language sheet title
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get settingsLanguage;

  /// Language option: follow the device language
  ///
  /// In de, this message translates to:
  /// **'Systemsprache'**
  String get settingsLanguageSystem;

  /// Language sheet: explanation under the system option
  ///
  /// In de, this message translates to:
  /// **'Folgt der Sprache deines Handys'**
  String get settingsLanguageSystemHint;

  /// Profile section label in settings
  ///
  /// In de, this message translates to:
  /// **'PROFIL'**
  String get settingsSectionProfile;

  /// Location setting title
  ///
  /// In de, this message translates to:
  /// **'Standort'**
  String get settingsLocation;

  /// Location loading state
  ///
  /// In de, this message translates to:
  /// **'Wird geladen …'**
  String get settingsLocationLoading;

  /// Location not set message
  ///
  /// In de, this message translates to:
  /// **'Kein Ort gesetzt'**
  String get settingsLocationNotSet;

  /// Tooltip for remove location button
  ///
  /// In de, this message translates to:
  /// **'Standort entfernen'**
  String get settingsRemoveLocation;

  /// Error message when saving location fails
  ///
  /// In de, this message translates to:
  /// **'Ort konnte nicht gespeichert werden.'**
  String get settingsLocationFailed;

  /// Confirmation dialog title for removing location
  ///
  /// In de, this message translates to:
  /// **'Standort entfernen?'**
  String get settingsClearLocationTitle;

  /// Confirmation dialog message for removing location
  ///
  /// In de, this message translates to:
  /// **'Ohne Standort kannst du den lokalen Feed nicht nutzen, bis du wieder einen Ort waehlst.'**
  String get settingsClearLocationMessage;

  /// Confirmation button for removing location
  ///
  /// In de, this message translates to:
  /// **'Entfernen'**
  String get settingsClearLocationButton;

  /// Error message when removing location fails
  ///
  /// In de, this message translates to:
  /// **'Entfernen fehlgeschlagen. Bitte erneut versuchen.'**
  String get settingsClearLocationError;

  /// Privacy section label in settings (blocked accounts etc.)
  ///
  /// In de, this message translates to:
  /// **'PRIVATSPHÄRE'**
  String get settingsSectionPrivacy;

  /// Settings tile that opens the blocked accounts list
  ///
  /// In de, this message translates to:
  /// **'Blockierte Konten'**
  String get settingsBlockedAccounts;

  /// Subtitle of the blocked accounts tile
  ///
  /// In de, this message translates to:
  /// **'Blockierungen ansehen und aufheben'**
  String get settingsBlockedAccountsSubtitle;

  /// Settings section label for personalization / usage data toggles
  ///
  /// In de, this message translates to:
  /// **'DATEN & PERSONALISIERUNG'**
  String get settingsSectionData;

  /// Toggle title: personalized feed + daily ranking (personalized_feed)
  ///
  /// In de, this message translates to:
  /// **'Personalisierter Feed'**
  String get settingsPersonalized;

  /// Subtitle of the personalized feed toggle
  ///
  /// In de, this message translates to:
  /// **'Feed und Tagesranking passen sich deinen Interessen an'**
  String get settingsPersonalizedSubtitle;

  /// Toggle title: opt-in for impression tracking (impressions_enabled)
  ///
  /// In de, this message translates to:
  /// **'Nutzungsdaten teilen'**
  String get settingsImpressions;

  /// Subtitle of the usage data toggle, explains what is collected
  ///
  /// In de, this message translates to:
  /// **'Welche Posts du wie lange ansiehst – hilft, Empfehlungen zu verbessern'**
  String get settingsImpressionsSubtitle;

  /// Confirm dialog title when turning impression tracking off
  ///
  /// In de, this message translates to:
  /// **'Nutzungsdaten nicht mehr teilen?'**
  String get settingsImpressionsOffTitle;

  /// Confirm dialog message: turning off deletes collected impressions on the server
  ///
  /// In de, this message translates to:
  /// **'Bereits gesammelte Nutzungsdaten werden gelöscht. Du kannst das jederzeit wieder einschalten.'**
  String get settingsImpressionsOffMessage;

  /// Confirm button when turning impression tracking off
  ///
  /// In de, this message translates to:
  /// **'Ausschalten & löschen'**
  String get settingsImpressionsOffButton;

  /// Snackbar when saving a privacy toggle failed
  ///
  /// In de, this message translates to:
  /// **'Einstellung konnte nicht gespeichert werden.'**
  String get settingsPrivacyToggleFailed;

  /// Header of the blocked accounts screen
  ///
  /// In de, this message translates to:
  /// **'Blockierte Konten'**
  String get blockedTitle;

  /// Empty state of the blocked accounts list
  ///
  /// In de, this message translates to:
  /// **'Du hast niemanden blockiert.'**
  String get blockedEmpty;

  /// Error state when GET /users/blocked fails
  ///
  /// In de, this message translates to:
  /// **'Die Liste konnte nicht geladen werden.'**
  String get blockedLoadFailed;

  /// Retry button in the error state
  ///
  /// In de, this message translates to:
  /// **'Erneut versuchen'**
  String get blockedRetry;

  /// Subtitle per row; date is already formatted
  ///
  /// In de, this message translates to:
  /// **'Blockiert am {date}'**
  String blockedSince(String date);

  /// Button per row to unblock a user
  ///
  /// In de, this message translates to:
  /// **'Aufheben'**
  String get blockedUnblock;

  /// Title of the unblock confirm dialog
  ///
  /// In de, this message translates to:
  /// **'{name} nicht mehr blockieren?'**
  String blockedUnblockTitle(String name);

  /// Message of the unblock confirm dialog
  ///
  /// In de, this message translates to:
  /// **'{name} kann dir dann wieder schreiben und deine Inhalte sehen.'**
  String blockedUnblockMessage(String name);

  /// Snackbar after a successful unblock
  ///
  /// In de, this message translates to:
  /// **'{name} ist nicht mehr blockiert.'**
  String blockedUnblocked(String name);

  /// Snackbar when unblocking fails
  ///
  /// In de, this message translates to:
  /// **'Aufheben fehlgeschlagen. Versuch es erneut.'**
  String get blockedUnblockFailed;

  /// Legal section label in settings
  ///
  /// In de, this message translates to:
  /// **'RECHTLICHES'**
  String get settingsSectionLegal;

  /// Privacy/GDPR setting title
  ///
  /// In de, this message translates to:
  /// **'Datenschutz (DSGVO)'**
  String get settingsPrivacy;

  /// Privacy setting subtitle
  ///
  /// In de, this message translates to:
  /// **'Wie wir mit deinen Daten umgehen'**
  String get settingsPrivacySubtitle;

  /// Account section label in settings
  ///
  /// In de, this message translates to:
  /// **'KONTO'**
  String get settingsSectionAccount;

  /// Logout button text
  ///
  /// In de, this message translates to:
  /// **'Abmelden'**
  String get settingsLogout;

  /// Delete account button text
  ///
  /// In de, this message translates to:
  /// **'Account löschen'**
  String get settingsDeleteAccount;

  /// Logout confirmation dialog title
  ///
  /// In de, this message translates to:
  /// **'Abmelden?'**
  String get settingsLogoutTitle;

  /// Logout confirmation dialog message
  ///
  /// In de, this message translates to:
  /// **'Du wirst von diesem Gerät abgemeldet.'**
  String get settingsLogoutMessage;

  /// Logout-Warndialog (pending/failed Nachrichten in der Outbox): Titel
  ///
  /// In de, this message translates to:
  /// **'Nachrichten gehen verloren'**
  String get settingsLogoutUnsentTitle;

  /// Logout-Warndialog: Text in der roten Box
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Nachricht noch nicht gesendet} other{{count} Nachrichten noch nicht gesendet}}'**
  String settingsLogoutUnsentCount(int count);

  /// Logout-Warndialog: Erklärung unter der Box (Plural wegen sie/ist vs. sind)
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{Beim Abmelden wird sie endgültig gelöscht. Bleib angemeldet, bis sie gesendet ist.} other{Beim Abmelden werden sie endgültig gelöscht. Bleib angemeldet, bis sie gesendet sind.}}'**
  String settingsLogoutUnsentHint(int count);

  /// Logout-Warndialog: zweitrangiger, roter Bestätigen-Button
  ///
  /// In de, this message translates to:
  /// **'Trotzdem abmelden'**
  String get settingsLogoutAnyway;

  /// Delete account confirmation dialog title
  ///
  /// In de, this message translates to:
  /// **'Account löschen?'**
  String get settingsDeleteAccountTitle;

  /// Delete account confirmation dialog message
  ///
  /// In de, this message translates to:
  /// **'Dein Account, alle Posts, Votes und Kommentare werden dauerhaft gelöscht. Das lässt sich nicht rückgängig machen.'**
  String get settingsDeleteAccountMessage;

  /// Delete account confirmation button
  ///
  /// In de, this message translates to:
  /// **'Endgültig löschen'**
  String get settingsDeleteAccountButton;

  /// Error message when account deletion fails
  ///
  /// In de, this message translates to:
  /// **'Löschen fehlgeschlagen. Bitte später erneut versuchen.'**
  String get settingsDeleteFailed;

  /// Generic cancel button in settings dialogs
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get settingsCancelButton;

  /// GDPR/Privacy screen title
  ///
  /// In de, this message translates to:
  /// **'Datenschutz'**
  String get settingsDsgvoTitle;

  /// Confirmation dialog title for clearing search history
  ///
  /// In de, this message translates to:
  /// **'Suchverlauf löschen?'**
  String get searchClearHistoryTitle;

  /// Confirmation dialog message for clearing search history
  ///
  /// In de, this message translates to:
  /// **'Dies entfernt alle kürzlichen Suchen von diesem Gerät.'**
  String get searchClearHistoryMessage;

  /// Cancel button in search dialogs
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get searchCancelButton;

  /// Clear button in search history
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get searchClearButton;

  /// Search input placeholder
  ///
  /// In de, this message translates to:
  /// **'Nutzer suchen'**
  String get searchPlaceholder;

  /// Message when no users match search
  ///
  /// In de, this message translates to:
  /// **'Keine Nutzer gefunden'**
  String get searchNoUsersFound;

  /// Hint when query is too short
  ///
  /// In de, this message translates to:
  /// **'Mindestens 2 Zeichen eintippen'**
  String get searchMinCharacters;

  /// Recent searches header
  ///
  /// In de, this message translates to:
  /// **'Kürzlich'**
  String get searchHistoryRecent;

  /// Empty state title for search history
  ///
  /// In de, this message translates to:
  /// **'Keine kürzlichen Suchen'**
  String get searchHistoryEmpty;

  /// Empty state message for search history
  ///
  /// In de, this message translates to:
  /// **'Erkunde die App – deine letzten Suchen\nwerden hier angezeigt.'**
  String get searchHistoryEmptyMessage;

  /// Dialog title for restoring chats from backup
  ///
  /// In de, this message translates to:
  /// **'Chats wiederherstellen'**
  String get keyRestoreTitle;

  /// Dialog message for restoring chats
  ///
  /// In de, this message translates to:
  /// **'Deine Chats wurden mit einem anderen Passwort gesichert. Gib dein vorheriges Passwort ein, um sie wiederherzustellen.'**
  String get keyRestoreMessage;

  /// Label for password input in restore dialog
  ///
  /// In de, this message translates to:
  /// **'Vorheriges Passwort'**
  String get keyRestorePasswordLabel;

  /// Error message for incorrect backup password
  ///
  /// In de, this message translates to:
  /// **'Das Passwort passt nicht. Versuch es nochmal.'**
  String get keyRestoreWrongPassword;

  /// Button to restore chats
  ///
  /// In de, this message translates to:
  /// **'Wiederherstellen'**
  String get keyRestoreButton;

  /// Cancel button in key restore dialogs
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get keyRestoreCancelButton;

  /// Emergency option to reset chats without password
  ///
  /// In de, this message translates to:
  /// **'Passwort vergessen? Chats zurücksetzen'**
  String get keyRestoreForgotPassword;

  /// Dialog title for emergency chat reset
  ///
  /// In de, this message translates to:
  /// **'Chats zurücksetzen?'**
  String get keyRestoreResetTitle;

  /// Warning message for emergency chat reset
  ///
  /// In de, this message translates to:
  /// **'Das lässt sich nicht rückgängig machen. Bitte lies kurz, was passiert:'**
  String get keyRestoreResetMessage;

  /// First consequence of chat reset
  ///
  /// In de, this message translates to:
  /// **'Deine bisherigen Nachrichten sind auf allen Geräten nicht mehr lesbar.'**
  String get keyRestoreResetConsequence1;

  /// Second consequence of chat reset
  ///
  /// In de, this message translates to:
  /// **'Andere angemeldete Geräte werden abgemeldet.'**
  String get keyRestoreResetConsequence2;

  /// Third consequence/positive note of chat reset
  ///
  /// In de, this message translates to:
  /// **'Neue Chats funktionieren ganz normal.'**
  String get keyRestoreResetConsequence3;

  /// Button to execute emergency chat reset
  ///
  /// In de, this message translates to:
  /// **'Chats zurücksetzen'**
  String get keyRestoreResetButton;

  /// Dialog title for recovering lost post draft
  ///
  /// In de, this message translates to:
  /// **'Entwurf wiederherstellen?'**
  String get appDraftRestoreTitle;

  /// Dialog message for recovering lost post draft
  ///
  /// In de, this message translates to:
  /// **'Du hast einen unfertigen Post.'**
  String get appDraftRestoreMessage;

  /// Button to discard post draft
  ///
  /// In de, this message translates to:
  /// **'Verwerfen'**
  String get appDraftDiscardButton;

  /// Button to restore post draft
  ///
  /// In de, this message translates to:
  /// **'Wiederherstellen'**
  String get appDraftRestoreButton;

  /// Snackbar when story deletion fails
  ///
  /// In de, this message translates to:
  /// **'Story konnte nicht gelöscht werden'**
  String get storyDeleteFailedSnackbar;

  /// Header text in viewer for own story
  ///
  /// In de, this message translates to:
  /// **'Deine Story'**
  String get storyYourStory;

  /// Title in delete sheet of story viewer
  ///
  /// In de, this message translates to:
  /// **'Story löschen'**
  String get storyDeleteTitle;

  /// Cancel button in delete sheet
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get storyDeleteCancel;

  /// Error when formatting image to 9:16 aspect ratio
  ///
  /// In de, this message translates to:
  /// **'Bild konnte nicht verarbeitet werden'**
  String get storyProcessingError;

  /// Error when uploading story
  ///
  /// In de, this message translates to:
  /// **'Story-Upload fehlgeschlagen'**
  String get storyUploadError;

  /// Header in create screen
  ///
  /// In de, this message translates to:
  /// **'Neue Story'**
  String get storyCreateTitle;

  /// Hint in the viewfinder area of the create screen
  ///
  /// In de, this message translates to:
  /// **'Foto aufnehmen oder aus der Galerie wählen'**
  String get storyPickHint;

  /// Small hint below the pick hint
  ///
  /// In de, this message translates to:
  /// **'24H sichtbar'**
  String get storyVisibleTime;

  /// Label below the gallery button
  ///
  /// In de, this message translates to:
  /// **'Galerie'**
  String get storySourceGallery;

  /// Accessibility label of the shutter button
  ///
  /// In de, this message translates to:
  /// **'Kamera'**
  String get storySourceCamera;

  /// Button text while uploading
  ///
  /// In de, this message translates to:
  /// **'Wird geteilt...'**
  String get storyUploadingButton;

  /// Button text for sharing story
  ///
  /// In de, this message translates to:
  /// **'Teilen'**
  String get storyShareButton;

  /// Header of the story preview stage
  ///
  /// In de, this message translates to:
  /// **'Vorschau'**
  String get storyPreviewTitle;

  /// Title of the suspended screen
  ///
  /// In de, this message translates to:
  /// **'Konto gesperrt'**
  String get suspendedTitle;

  /// Temporary suspension; date is already formatted (date + time)
  ///
  /// In de, this message translates to:
  /// **'Dein Konto ist bis {date} gesperrt.'**
  String suspendedUntil(String date);

  /// Permanent suspension (banned_until year 9999)
  ///
  /// In de, this message translates to:
  /// **'Dein Konto ist dauerhaft gesperrt.'**
  String get suspendedPermanent;

  /// Small label above the ban reason
  ///
  /// In de, this message translates to:
  /// **'GRUND'**
  String get suspendedReasonLabel;

  /// Hint below a temporary suspension
  ///
  /// In de, this message translates to:
  /// **'Danach kannst du dich wieder ganz normal anmelden.'**
  String get suspendedHint;

  /// Button on the suspended screen
  ///
  /// In de, this message translates to:
  /// **'Zurück zum Login'**
  String get suspendedBack;

  /// Small red button on the suspended screen, opens the delete dialog (no token needed)
  ///
  /// In de, this message translates to:
  /// **'Konto löschen'**
  String get suspendedDelete;

  /// Title of the delete dialog for suspended accounts
  ///
  /// In de, this message translates to:
  /// **'Konto endgültig löschen?'**
  String get suspendedDeleteTitle;

  /// Warning text in the delete dialog for suspended accounts
  ///
  /// In de, this message translates to:
  /// **'Dein Konto, alle Posts, Votes, Kommentare und Chats werden dauerhaft gelöscht. Das lässt sich nicht rückgängig machen. Bestätige mit deinen Login-Daten.'**
  String get suspendedDeleteMessage;

  /// Red confirm button in the delete dialog
  ///
  /// In de, this message translates to:
  /// **'Endgültig löschen'**
  String get suspendedDeleteConfirm;

  /// Cancel button in the delete dialog
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get suspendedDeleteCancel;

  /// 429 from POST /users/delete (5 per minute)
  ///
  /// In de, this message translates to:
  /// **'Zu viele Versuche. Warte kurz und versuch es dann nochmal.'**
  String get suspendedDeleteTooMany;

  /// Unexpected error (422, 500, ...) in the delete dialog
  ///
  /// In de, this message translates to:
  /// **'Löschen fehlgeschlagen. Bitte später erneut versuchen.'**
  String get suspendedDeleteFailed;

  /// SnackBar on the login screen after a suspended account was deleted
  ///
  /// In de, this message translates to:
  /// **'Dein Konto wurde gelöscht.'**
  String get suspendedDeleted;

  /// Moderation section label in settings, only visible for moderators/admins
  ///
  /// In de, this message translates to:
  /// **'MODERATION'**
  String get settingsSectionModeration;

  /// Settings tile that opens the moderation area
  ///
  /// In de, this message translates to:
  /// **'Moderation'**
  String get settingsModeration;

  /// Subtitle of the moderation tile
  ///
  /// In de, this message translates to:
  /// **'Meldungen prüfen'**
  String get settingsModerationSubtitle;

  /// Title of the moderation home screen
  ///
  /// In de, this message translates to:
  /// **'Moderation'**
  String get moderationTitle;

  /// Tab in the moderation area: report queue
  ///
  /// In de, this message translates to:
  /// **'Meldungen'**
  String get moderationTabReports;

  /// Tab in the moderation area: audit log (admins only)
  ///
  /// In de, this message translates to:
  /// **'Protokoll'**
  String get moderationTabAudit;

  /// Report queue filter chip: pending reports
  ///
  /// In de, this message translates to:
  /// **'Offen'**
  String get moderationFilterPending;

  /// Report queue filter chip: dismissed reports
  ///
  /// In de, this message translates to:
  /// **'Abgelehnt'**
  String get moderationFilterDismissed;

  /// Report queue filter chip: reports where action was taken
  ///
  /// In de, this message translates to:
  /// **'Erledigt'**
  String get moderationFilterActionTaken;

  /// Empty state of the pending report queue
  ///
  /// In de, this message translates to:
  /// **'Keine offenen Meldungen. Alles sauber!'**
  String get moderationEmptyPending;

  /// Empty state of the dismissed report list
  ///
  /// In de, this message translates to:
  /// **'Noch keine abgelehnten Meldungen.'**
  String get moderationEmptyDismissed;

  /// Empty state of the action-taken report list
  ///
  /// In de, this message translates to:
  /// **'Noch keine erledigten Meldungen.'**
  String get moderationEmptyActionTaken;

  /// Error state of the report queue
  ///
  /// In de, this message translates to:
  /// **'Die Meldungen konnten nicht geladen werden.'**
  String get moderationLoadFailed;

  /// Retry button in the report queue (first load and load more)
  ///
  /// In de, this message translates to:
  /// **'Erneut versuchen'**
  String get moderationRetry;

  /// How many reports a queue entry has
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Meldung} other{{count} Meldungen}}'**
  String moderationReportCount(int count);

  /// When the newest report came in (queue card header)
  ///
  /// In de, this message translates to:
  /// **'zuletzt {date}'**
  String moderationLastReported(String date);

  /// Badge on a queue card: the reported user is currently banned
  ///
  /// In de, this message translates to:
  /// **'Gesperrt'**
  String get moderationBanned;

  /// Badge on a queue card: the reported user is banned forever
  ///
  /// In de, this message translates to:
  /// **'Dauerhaft gesperrt'**
  String get moderationBannedPermanent;

  /// Queue card: the user deleted the content, the text shown is the copy from the time of the report
  ///
  /// In de, this message translates to:
  /// **'Vom User gelöscht – Stand beim Melden'**
  String get moderationContentDeleted;

  /// Queue card: the server sent no preview
  ///
  /// In de, this message translates to:
  /// **'Keine Vorschau verfügbar'**
  String get moderationNoPreview;

  /// Queue card: expands the free-text notes the reporters wrote
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Anmerkung anzeigen} other{{count} Anmerkungen anzeigen}}'**
  String moderationShowDetails(int count);

  /// Queue card: collapses the reporters' notes again
  ///
  /// In de, this message translates to:
  /// **'Anmerkungen ausblenden'**
  String get moderationHideDetails;

  /// Queue card button: the reports were unfounded (status dismissed)
  ///
  /// In de, this message translates to:
  /// **'Kein Verstoß'**
  String get moderationDismiss;

  /// Queue card button: opens the sheet with the possible actions (remove, ban, unban, mark as done)
  ///
  /// In de, this message translates to:
  /// **'Eingreifen'**
  String get moderationTakeAction;

  /// Title of the action sheet opened by 'Take action' on a queue card
  ///
  /// In de, this message translates to:
  /// **'Was möchtest du tun?'**
  String get moderationActionSheetTitle;

  /// Action sheet: explanation under 'Remove post/comment/story'
  ///
  /// In de, this message translates to:
  /// **'Für alle ausgeblendet. Die Meldungen gelten damit als erledigt.'**
  String get moderationActionRemoveHint;

  /// Action sheet: explanation under 'Remove profile picture'
  ///
  /// In de, this message translates to:
  /// **'Name und Bio bleiben. Die Meldungen bleiben offen.'**
  String get moderationActionRemovePictureHint;

  /// Action sheet: explanation under 'Ban {username}'
  ///
  /// In de, this message translates to:
  /// **'Die Person wird abgemeldet und kann sich bis zum Ende der Sperre nicht anmelden. Die Meldungen bleiben offen.'**
  String get moderationActionBanHint;

  /// Action sheet: explanation under 'Just mark as done' (status action_taken)
  ///
  /// In de, this message translates to:
  /// **'Z. B. wenn es schon anders geklärt ist. Die Karte wandert zu „Erledigt“.'**
  String get moderationActionMarkDoneHint;

  /// Action sheet: hint when the reported user has the same or a higher role
  ///
  /// In de, this message translates to:
  /// **'Gleicher oder höherer Rang als du. Du kannst die Meldungen nur als erledigt markieren.'**
  String get moderationActionRestricted;

  /// Action sheet option: mark the reports as handled without removing or banning (status action_taken)
  ///
  /// In de, this message translates to:
  /// **'Nur als erledigt markieren'**
  String get moderationMarkDone;

  /// Snackbar when dismissing / marking a report as done failed
  ///
  /// In de, this message translates to:
  /// **'Konnte nicht gespeichert werden. Versuch es nochmal.'**
  String get moderationResolveFailed;

  /// Title of the moderator removal sheet for a post
  ///
  /// In de, this message translates to:
  /// **'Beitrag entfernen'**
  String get moderationRemoveTitlePost;

  /// Title of the moderator removal sheet for a comment
  ///
  /// In de, this message translates to:
  /// **'Kommentar entfernen'**
  String get moderationRemoveTitleComment;

  /// Title of the moderator removal sheet for a story
  ///
  /// In de, this message translates to:
  /// **'Story entfernen'**
  String get moderationRemoveTitleStory;

  /// Title of the moderator removal sheet for a profile picture (reported user)
  ///
  /// In de, this message translates to:
  /// **'Profilbild entfernen'**
  String get moderationRemoveTitleProfilePicture;

  /// Section label above the reason chips in the removal sheet
  ///
  /// In de, this message translates to:
  /// **'Grund'**
  String get moderationRemoveReasonLabel;

  /// Hint of the optional details field in the removal sheet; the affected user sees this text (GET /users/moderation) and it goes into the audit log
  ///
  /// In de, this message translates to:
  /// **'Begründung für die Person (optional)'**
  String get moderationRemoveDetailsHint;

  /// Info line above the remove button; content is archived for 180 days, not deleted
  ///
  /// In de, this message translates to:
  /// **'Für alle sofort ausgeblendet. Ein Admin kann es 180 Tage lang wiederherstellen.'**
  String get moderationRemoveHint;

  /// Confirm button of the removal sheet
  ///
  /// In de, this message translates to:
  /// **'Entfernen'**
  String get moderationRemoveConfirm;

  /// Title of the ban sheet
  ///
  /// In de, this message translates to:
  /// **'{username} sperren'**
  String moderationBanTitle(String username);

  /// Section label above the duration chips in the ban sheet
  ///
  /// In de, this message translates to:
  /// **'Dauer'**
  String get moderationBanDurationLabel;

  /// Duration chip in the ban sheet
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Tag} other{{count} Tage}}'**
  String moderationBanDays(int count);

  /// Duration chip for a permanent ban (admins only)
  ///
  /// In de, this message translates to:
  /// **'Dauerhaft'**
  String get moderationBanPermanent;

  /// Section label above the required reason field in the ban sheet
  ///
  /// In de, this message translates to:
  /// **'Begründung'**
  String get moderationBanReasonLabel;

  /// Hint of the required reason field; the banned user sees it on the suspended screen
  ///
  /// In de, this message translates to:
  /// **'Die Person sieht diesen Text beim Login'**
  String get moderationBanReasonHint;

  /// Info line above the ban button when the user is not banned yet
  ///
  /// In de, this message translates to:
  /// **'Die Person wird sofort abgemeldet.'**
  String get moderationBanHintNew;

  /// Info line above the ban button when the user is already banned
  ///
  /// In de, this message translates to:
  /// **'Ersetzt die laufende Sperre.'**
  String get moderationBanHintReplace;

  /// Confirm button of the ban sheet
  ///
  /// In de, this message translates to:
  /// **'Sperren'**
  String get moderationBanConfirm;

  /// Button on a report card to lift the reported user's ban
  ///
  /// In de, this message translates to:
  /// **'Entsperren'**
  String get moderationUnban;

  /// Snackbar after banning a user from the report queue
  ///
  /// In de, this message translates to:
  /// **'{username} wurde gesperrt'**
  String moderationUserBanned(String username);

  /// Snackbar when the backend answers 403 to a moderation action (rank rule or moderator limit)
  ///
  /// In de, this message translates to:
  /// **'Dafür fehlt dir die Berechtigung'**
  String get moderationForbidden;

  /// Snackbar when a moderation action (remove, ban, unban) failed
  ///
  /// In de, this message translates to:
  /// **'Aktion fehlgeschlagen. Bitte versuche es erneut.'**
  String get moderationActionFailed;

  /// Title of the confirm dialog before lifting a ban
  ///
  /// In de, this message translates to:
  /// **'{username} entsperren?'**
  String moderationUnbanTitle(String username);

  /// Message of the confirm dialog before lifting a ban
  ///
  /// In de, this message translates to:
  /// **'Die Person kann sich sofort wieder anmelden.'**
  String get moderationUnbanMessage;

  /// Snackbar after lifting a ban from the report queue
  ///
  /// In de, this message translates to:
  /// **'{username} wurde entsperrt'**
  String moderationUserUnbanned(String username);

  /// Snackbar after a moderator removed a post, comment or story
  ///
  /// In de, this message translates to:
  /// **'Inhalt entfernt'**
  String get moderationContentRemoved;

  /// Snackbar after a moderator removed a profile picture; the user reports stay open because they may concern name or bio
  ///
  /// In de, this message translates to:
  /// **'Profilbild entfernt. Die Meldungen bleiben offen.'**
  String get moderationPictureRemoved;

  /// Title of the screen listing moderation actions against the current user (GET /users/moderation)
  ///
  /// In de, this message translates to:
  /// **'Kontostatus'**
  String get accountStatusTitle;

  /// Empty state of the account status screen
  ///
  /// In de, this message translates to:
  /// **'Gegen dich liegen keine Maßnahmen vor.'**
  String get accountStatusEmpty;

  /// Error state / snackbar when loading the account status failed
  ///
  /// In de, this message translates to:
  /// **'Dein Kontostatus konnte nicht geladen werden.'**
  String get accountStatusLoadFailed;

  /// Account status card title: a moderator removed one of your posts
  ///
  /// In de, this message translates to:
  /// **'Beitrag entfernt'**
  String get accountStatusRemovedPost;

  /// Account status card title: a moderator removed one of your comments
  ///
  /// In de, this message translates to:
  /// **'Kommentar entfernt'**
  String get accountStatusRemovedComment;

  /// Account status card title: a moderator removed one of your stories
  ///
  /// In de, this message translates to:
  /// **'Story entfernt'**
  String get accountStatusRemovedStory;

  /// Account status card title: a moderator removed your profile picture
  ///
  /// In de, this message translates to:
  /// **'Profilbild entfernt'**
  String get accountStatusRemovedPicture;

  /// Account status card title for a temporary ban
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{Konto für 1 Tag gesperrt} other{Konto für {count} Tage gesperrt}}'**
  String accountStatusBanned(int count);

  /// Account status card title for a permanent ban
  ///
  /// In de, this message translates to:
  /// **'Konto dauerhaft gesperrt'**
  String get accountStatusBannedPermanent;

  /// Badge on an account status card: an admin restored the removed content
  ///
  /// In de, this message translates to:
  /// **'Wiederhergestellt'**
  String get accountStatusRestored;

  /// Account status card: label above the reason (category or ban text)
  ///
  /// In de, this message translates to:
  /// **'Grund'**
  String get accountStatusReasonLabel;

  /// Account status card: label above the optional explanation the moderator wrote
  ///
  /// In de, this message translates to:
  /// **'Hinweis der Moderation'**
  String get accountStatusNoteLabel;

  /// Account status card: label above the text copy of the removed content
  ///
  /// In de, this message translates to:
  /// **'Dein Inhalt'**
  String get accountStatusSnapshotLabel;

  /// Subtitle of the account status tile in settings
  ///
  /// In de, this message translates to:
  /// **'Entfernte Inhalte und Sperren'**
  String get settingsAccountStatusSubtitle;

  /// Activity item title: a moderator removed some of your content
  ///
  /// In de, this message translates to:
  /// **'Inhalt entfernt'**
  String get profileActivityContentRemoved;

  /// Activity item title: an admin restored previously removed content
  ///
  /// In de, this message translates to:
  /// **'Inhalt wiederhergestellt'**
  String get profileActivityContentRestored;

  /// Activity item subtitle for moderation events; tapping opens the account status screen
  ///
  /// In de, this message translates to:
  /// **'Tippe für Details'**
  String get profileActivityModerationSubtitle;

  /// Badge on a ban card in account status: the ban was lifted early by a moderator
  ///
  /// In de, this message translates to:
  /// **'Vorzeitig aufgehoben am {date}'**
  String accountStatusLifted(String date);

  /// Activity item title: a moderator lifted the account ban early
  ///
  /// In de, this message translates to:
  /// **'Sperre aufgehoben'**
  String get profileActivityAccountUnbanned;

  /// Fallback title of the moderator user detail screen when the username is not known yet
  ///
  /// In de, this message translates to:
  /// **'Account'**
  String get userDetailTitle;

  /// User detail screen: the account has the same or a higher role (403) or is your own (400)
  ///
  /// In de, this message translates to:
  /// **'Diesen Account darfst du nicht moderieren.'**
  String get userDetailForbidden;

  /// User detail screen: the account does not exist (404)
  ///
  /// In de, this message translates to:
  /// **'Diesen Account gibt es nicht mehr.'**
  String get userDetailNotFound;

  /// User detail screen: error state / snackbar when loading failed
  ///
  /// In de, this message translates to:
  /// **'Der Account konnte nicht geladen werden.'**
  String get userDetailLoadFailed;

  /// Role pill on the user detail screen
  ///
  /// In de, this message translates to:
  /// **'User'**
  String get userDetailRoleUser;

  /// Role pill on the user detail screen
  ///
  /// In de, this message translates to:
  /// **'Moderator'**
  String get userDetailRoleModerator;

  /// Role pill on the user detail screen
  ///
  /// In de, this message translates to:
  /// **'Admin'**
  String get userDetailRoleAdmin;

  /// User detail screen: account creation date
  ///
  /// In de, this message translates to:
  /// **'Mitglied seit {date}'**
  String userDetailMemberSince(String date);

  /// User detail screen: title of the red ban card for a temporary ban
  ///
  /// In de, this message translates to:
  /// **'Gesperrt bis {date}'**
  String userDetailBannedUntil(String date);

  /// User detail screen: stat tile label, open reports against the user and their content
  ///
  /// In de, this message translates to:
  /// **'Offene Meldungen'**
  String get userDetailReportsPending;

  /// User detail screen: stat tile label, all reports ever
  ///
  /// In de, this message translates to:
  /// **'Meldungen gesamt'**
  String get userDetailReportsTotal;

  /// User detail screen: section title above the moderation log entries
  ///
  /// In de, this message translates to:
  /// **'Letzte Maßnahmen'**
  String get userDetailRecentActions;

  /// User detail screen: empty state of the recent actions section
  ///
  /// In de, this message translates to:
  /// **'Noch keine Maßnahmen.'**
  String get userDetailNoActions;

  /// Log entry title: ban without known duration (old entries)
  ///
  /// In de, this message translates to:
  /// **'Konto gesperrt'**
  String get userDetailLogBan;

  /// Log entry title: a moderator lifted a ban
  ///
  /// In de, this message translates to:
  /// **'Sperre aufgehoben'**
  String get userDetailLogUnban;

  /// Log entry title: reports resolved as no violation
  ///
  /// In de, this message translates to:
  /// **'Meldungen abgelehnt'**
  String get userDetailLogDismissed;

  /// Log entry title: reports resolved with action taken
  ///
  /// In de, this message translates to:
  /// **'Meldungen erledigt'**
  String get userDetailLogResolved;

  /// Log entry title: an admin changed the user's role
  ///
  /// In de, this message translates to:
  /// **'Rolle geändert: {oldRole} → {newRole}'**
  String userDetailLogRoleChange(String oldRole, String newRole);

  /// Log entry title: an admin restored removed content
  ///
  /// In de, this message translates to:
  /// **'Inhalt wiederhergestellt'**
  String get userDetailLogRestored;

  /// Log entry title: action type this app version does not know yet
  ///
  /// In de, this message translates to:
  /// **'Unbekannte Aktion'**
  String get userDetailLogUnknown;

  /// Log entry: which moderator did it
  ///
  /// In de, this message translates to:
  /// **'von {username}'**
  String userDetailLogBy(String username);

  /// Log entry: the moderator's account no longer exists
  ///
  /// In de, this message translates to:
  /// **'von gelöschtem Account'**
  String get userDetailLogDeletedModerator;

  /// Log entry: label above the text copy of the removed content
  ///
  /// In de, this message translates to:
  /// **'Inhalt'**
  String get userDetailLogSnapshotLabel;

  /// Audit log entry: which user the action was against
  ///
  /// In de, this message translates to:
  /// **'gegen {username}'**
  String auditLogAgainst(String username);

  /// Audit log: empty state
  ///
  /// In de, this message translates to:
  /// **'Noch keine Moderations-Aktionen.'**
  String get auditEmpty;

  /// Audit log: empty state while a filter is active
  ///
  /// In de, this message translates to:
  /// **'Keine Einträge für diesen Filter.'**
  String get auditEmptyFiltered;

  /// Audit log: button to restore removed content
  ///
  /// In de, this message translates to:
  /// **'Wiederherstellen'**
  String get auditRestore;

  /// Audit log: restore confirm dialog title
  ///
  /// In de, this message translates to:
  /// **'Inhalt wiederherstellen?'**
  String get auditRestoreTitle;

  /// Audit log: restore confirm dialog message
  ///
  /// In de, this message translates to:
  /// **'Der Inhalt ist danach wieder für alle sichtbar. Die Person wird benachrichtigt.'**
  String get auditRestoreMessage;

  /// Audit log: snackbar + badge after a successful restore
  ///
  /// In de, this message translates to:
  /// **'Wiederhergestellt'**
  String get auditRestored;

  /// Audit log: post restored, its location was deleted meanwhile
  ///
  /// In de, this message translates to:
  /// **'Wiederhergestellt, aber ohne Ort (der Ort existiert nicht mehr)'**
  String get auditRestoredNoLocation;

  /// Audit log: restore returned 404
  ///
  /// In de, this message translates to:
  /// **'Nicht mehr wiederherstellbar: schon wiederhergestellt oder die Frist ist abgelaufen'**
  String get auditRestoreGone;

  /// Audit log: restore 409 for a comment
  ///
  /// In de, this message translates to:
  /// **'Der Post zu diesem Kommentar existiert nicht mehr. Stell zuerst den Post wieder her.'**
  String get auditRestoreConflictComment;

  /// Audit log: restore 409 for a story
  ///
  /// In de, this message translates to:
  /// **'Die Story ist inzwischen abgelaufen.'**
  String get auditRestoreConflictStory;

  /// Audit log: restore 409 for a profile picture
  ///
  /// In de, this message translates to:
  /// **'Die Person hat inzwischen ein neues Profilbild hochgeladen.'**
  String get auditRestoreConflictPicture;

  /// Audit log: restore 409, generic
  ///
  /// In de, this message translates to:
  /// **'Dieser Inhalt kann nicht wiederhergestellt werden.'**
  String get auditRestoreConflict;

  /// Audit log: restore 403 (rank rule)
  ///
  /// In de, this message translates to:
  /// **'Diese Person darfst du nicht moderieren.'**
  String get auditRestoreForbidden;

  /// Audit log: restore failed (network etc.)
  ///
  /// In de, this message translates to:
  /// **'Wiederherstellen fehlgeschlagen'**
  String get auditRestoreFailed;

  /// Audit log filter chip: no filter
  ///
  /// In de, this message translates to:
  /// **'Alle'**
  String get auditFilterAll;

  /// Audit log filter chip: bans and unbans
  ///
  /// In de, this message translates to:
  /// **'Sperren'**
  String get auditFilterBans;

  /// Audit log filter chip: removed posts/comments/stories/profile pictures
  ///
  /// In de, this message translates to:
  /// **'Entfernt'**
  String get auditFilterRemovals;

  /// Audit log filter chip: resolved or dismissed reports
  ///
  /// In de, this message translates to:
  /// **'Meldungen'**
  String get auditFilterResolved;

  /// Audit log filter chip: role changes
  ///
  /// In de, this message translates to:
  /// **'Rollen'**
  String get auditFilterRoles;

  /// Audit log filter chip: restored content
  ///
  /// In de, this message translates to:
  /// **'Wiederhergestellt'**
  String get auditFilterRestored;

  /// Audit log entry: the affected account no longer exists
  ///
  /// In de, this message translates to:
  /// **'gegen gelöschten Account'**
  String get auditLogDeletedTarget;

  /// Button in the user detail screen (admins only) and confirm button of the role sheet
  ///
  /// In de, this message translates to:
  /// **'Rolle ändern'**
  String get userDetailChangeRole;

  /// Snackbar after changing a user's role
  ///
  /// In de, this message translates to:
  /// **'{username} ist jetzt {role}'**
  String userDetailRoleChanged(String username, String role);

  /// Title of the change-role sheet
  ///
  /// In de, this message translates to:
  /// **'Rolle von {username}'**
  String roleSheetTitle(String username);

  /// Role sheet: explanation below the role 'User'
  ///
  /// In de, this message translates to:
  /// **'Normaler Account ohne Moderationsrechte.'**
  String get roleSheetUserHint;

  /// Role sheet: explanation below the role 'Moderator'
  ///
  /// In de, this message translates to:
  /// **'Prüft Meldungen, entfernt Inhalte und sperrt bis zu 30 Tage.'**
  String get roleSheetModeratorHint;

  /// Role sheet: badge on the role the user already has
  ///
  /// In de, this message translates to:
  /// **'Aktuell'**
  String get roleSheetCurrent;

  /// Role sheet: why 'Moderator' is disabled for a banned user
  ///
  /// In de, this message translates to:
  /// **'Gesperrte Accounts können nicht befördert werden.'**
  String get roleSheetBannedHint;

  /// Role sheet: label above the optional reason field
  ///
  /// In de, this message translates to:
  /// **'Begründung (optional)'**
  String get roleSheetReasonLabel;

  /// Role sheet: hint inside the reason field
  ///
  /// In de, this message translates to:
  /// **'Erscheint im Moderations-Protokoll'**
  String get roleSheetReasonHint;

  /// Snackbar nach Gruppe erstellen
  ///
  /// In de, this message translates to:
  /// **'„{name}“ wurde erstellt!'**
  String messengerGroupCreated(String name);

  /// Snackbar: Gruppe da, Bild-Upload danach fehlgeschlagen
  ///
  /// In de, this message translates to:
  /// **'Gruppe erstellt, aber das Bild konnte nicht hochgeladen werden. Du kannst es in den Gruppen-Infos nachholen.'**
  String get messengerGroupPictureFailed;

  /// Erstellen-Sheet: Überschrift
  ///
  /// In de, this message translates to:
  /// **'Neue Gruppe'**
  String get createGroupTitle;

  /// Erstellen-Sheet: Hinweis im Namensfeld
  ///
  /// In de, this message translates to:
  /// **'Gruppenname (optional)'**
  String get createGroupNameHint;

  /// Erstellen-Sheet: Button
  ///
  /// In de, this message translates to:
  /// **'Erstellen'**
  String get createGroupSubmit;

  /// Snackbar nach Beitritt per Code-Dialog
  ///
  /// In de, this message translates to:
  /// **'„{name}“ beigetreten!'**
  String messengerGroupJoined(String name);

  /// Gruppenbild: EXIF-Strip fehlgeschlagen
  ///
  /// In de, this message translates to:
  /// **'Bild konnte nicht verarbeitet werden.'**
  String get chatInfoPictureProcessFailed;

  /// Gruppenbild: 403
  ///
  /// In de, this message translates to:
  /// **'Nur Gründer und Admins können das Bild ändern.'**
  String get chatInfoPictureOnlyCreator;

  /// Gruppenbild: Upload-Fehler
  ///
  /// In de, this message translates to:
  /// **'Upload fehlgeschlagen. Versuch es erneut.'**
  String get chatInfoPictureUploadFailed;

  /// Gruppenbild: Erfolg
  ///
  /// In de, this message translates to:
  /// **'Gruppenbild aktualisiert.'**
  String get chatInfoPictureUpdated;

  /// Umbenennen-Dialog: Überschrift
  ///
  /// In de, this message translates to:
  /// **'Gruppe umbenennen'**
  String get chatInfoRenameTitle;

  /// Umbenennen-Dialog: Hinweis im Textfeld
  ///
  /// In de, this message translates to:
  /// **'Gruppenname'**
  String get chatInfoRenameHint;

  /// Umbenennen-Dialog: Button
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get chatInfoRenameSave;

  /// Snack nach erfolgreichem Umbenennen
  ///
  /// In de, this message translates to:
  /// **'Gruppe heißt jetzt „{name}“.'**
  String chatInfoRenamed(String name);

  /// Einladungs-Code: Fehler
  ///
  /// In de, this message translates to:
  /// **'Code konnte nicht erstellt werden. Versuch es erneut.'**
  String get chatInfoInviteCodeFailed;

  /// Snackbar nach Gruppe verlassen
  ///
  /// In de, this message translates to:
  /// **'Du hast die Gruppe verlassen.'**
  String get chatInfoLeftGroup;

  /// Gruppe verlassen: Fehler
  ///
  /// In de, this message translates to:
  /// **'Verlassen fehlgeschlagen. Versuch es erneut.'**
  String get chatInfoLeaveFailed;

  /// Hinweis-Dialog: Gründer will Gruppe verlassen
  ///
  /// In de, this message translates to:
  /// **'Du bist Gründer'**
  String get chatInfoCreatorLeaveTitle;

  /// Hinweis-Dialog: Gründer muss erst übergeben
  ///
  /// In de, this message translates to:
  /// **'Übergib die Gruppe zuerst an ein Mitglied: Tippe in der Liste auf die Person und wähle „Gruppe übergeben“. Danach kannst du sie verlassen.'**
  String get chatInfoCreatorLeaveMessage;

  /// Hinweis-Dialog: Gründer ist allein in der Gruppe (Button löscht direkt)
  ///
  /// In de, this message translates to:
  /// **'Du bist das einzige Mitglied, deshalb kannst du die Gruppe an niemanden übergeben. Du kannst sie stattdessen löschen – das lässt sich nicht rückgängig machen.'**
  String get chatInfoCreatorLeaveAloneMessage;

  /// Aktion im Info-Sheet (nur Gründer)
  ///
  /// In de, this message translates to:
  /// **'Gruppe löschen'**
  String get chatInfoDeleteGroup;

  /// Titel des Gruppe-löschen-Dialogs
  ///
  /// In de, this message translates to:
  /// **'{name} löschen?'**
  String chatInfoDeleteTitle(String name);

  /// Text des Gruppe-löschen-Dialogs
  ///
  /// In de, this message translates to:
  /// **'Die Gruppe wird für alle Mitglieder gelöscht, samt Verlauf. Das lässt sich nicht rückgängig machen.'**
  String get chatInfoDeleteMessage;

  /// Bestätigen-Button im Gruppe-löschen-Dialog
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get chatInfoDeleteConfirm;

  /// Snackbar nach Gruppe löschen
  ///
  /// In de, this message translates to:
  /// **'Gruppe gelöscht.'**
  String get chatInfoGroupDeleted;

  /// Button in einem reinen Hinweis-Dialog
  ///
  /// In de, this message translates to:
  /// **'Verstanden'**
  String get chatInfoGotIt;

  /// Einladungs-Code kopiert
  ///
  /// In de, this message translates to:
  /// **'Code kopiert!'**
  String get chatInfoCodeCopied;

  /// Beitritt über Einladungs-Card im Chat
  ///
  /// In de, this message translates to:
  /// **'Gruppe beigetreten! Du findest sie in deiner Chatliste.'**
  String get chatGroupJoinedHint;

  /// Create-Post: EXIF-Strip fehlgeschlagen
  ///
  /// In de, this message translates to:
  /// **'Bild konnte nicht verarbeitet werden'**
  String get createPostImageProcessFailed;

  /// Create-Post: Upload-Fehler
  ///
  /// In de, this message translates to:
  /// **'Bild-Upload fehlgeschlagen'**
  String get createPostImageUploadFailed;

  /// Create-Post: Server-Fehler
  ///
  /// In de, this message translates to:
  /// **'Post konnte nicht erstellt werden'**
  String get createPostFailed;

  /// Create-Post: unerwarteter Fehler
  ///
  /// In de, this message translates to:
  /// **'Etwas ist schiefgelaufen'**
  String get createPostSomethingWrong;

  /// Chatliste: Unterzeile der Anfragen-Zeile
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Person möchte dir schreiben} other{{count} Personen möchten dir schreiben}}'**
  String messengerRequestsSubtitle(int count);

  /// Streak-Länge (Bento-Card + Result-Chip, dort uppercase)
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Tag} other{{count} Tage}}'**
  String rankingStreakDays(int count);

  /// Leaderboard-Zeile: Anzahl Ratings
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 RATING} other{{count} RATINGS}}'**
  String rankingRatingsCount(int count);

  /// Du-Zeile: Abstand zum nächsten Platz
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{Noch 1 Punkt bis zum nächsten Platz} other{Noch {count} Punkte bis zum nächsten Platz}}'**
  String rankingPointsToNext(int count);

  /// Relative Zeit: < 1 Minute
  ///
  /// In de, this message translates to:
  /// **'gerade eben'**
  String get timeJustNow;

  /// Relative Zeit: Minuten (Kurzform)
  ///
  /// In de, this message translates to:
  /// **'vor {count} Min.'**
  String timeMinutesAgo(int count);

  /// Relative Zeit: Stunden (Kurzform)
  ///
  /// In de, this message translates to:
  /// **'vor {count} Std.'**
  String timeHoursAgo(int count);

  /// Relative Zeit: Tage (Kurzform), ab 7 Tagen Datum
  ///
  /// In de, this message translates to:
  /// **'vor {count} Tg.'**
  String timeDaysAgo(int count);

  /// Chat-Datumstrenner: heute
  ///
  /// In de, this message translates to:
  /// **'Heute'**
  String get timeToday;

  /// Chat-Datumstrenner: gestern
  ///
  /// In de, this message translates to:
  /// **'Gestern'**
  String get timeYesterday;

  /// Code-Screen: Ueberschrift
  ///
  /// In de, this message translates to:
  /// **'E-Mail bestätigen'**
  String get verifyTitle;

  /// Code-Screen: Untertitel mit der E-Mail-Adresse
  ///
  /// In de, this message translates to:
  /// **'Wir haben dir einen 6-stelligen Code an {email} geschickt.'**
  String verifySubtitle(String email);

  /// Code-Screen: Haupt-Button
  ///
  /// In de, this message translates to:
  /// **'Bestätigen'**
  String get verifyButton;

  /// Code-Screen: Link zum neuen Code
  ///
  /// In de, this message translates to:
  /// **'Code erneut senden'**
  String get verifyResend;

  /// Code-Screen: Countdown statt des Erneut-senden-Links
  ///
  /// In de, this message translates to:
  /// **'Neuer Code in {seconds} s'**
  String verifyResendIn(int seconds);

  /// Code-Screen: Hinweis nach erfolgreichem Erneut-senden
  ///
  /// In de, this message translates to:
  /// **'Neuer Code ist unterwegs.'**
  String get verifyResent;

  /// Code-Screen: Hinweis unter dem Erneut-senden-Link
  ///
  /// In de, this message translates to:
  /// **'Nichts angekommen? Schau auch im Spam-Ordner nach.'**
  String get verifySpamHint;

  /// Code-Screen: 400 (falsch, abgelaufen oder 5 Versuche weg)
  ///
  /// In de, this message translates to:
  /// **'Code falsch oder abgelaufen. Fordere bei Bedarf einen neuen an.'**
  String get verifyCodeInvalid;

  /// Code-Screen: 429 beim Bestaetigen
  ///
  /// In de, this message translates to:
  /// **'Zu viele Versuche. Warte kurz und versuch es dann nochmal.'**
  String get verifyTooManyRequests;

  /// Code-Screen: 429 beim Erneut-senden (60-s-Cooldown)
  ///
  /// In de, this message translates to:
  /// **'Bitte warte kurz, bevor du einen neuen Code anforderst.'**
  String get verifyCooldown;

  /// Code-Screen: unerwarteter Fehler (500 o.ae.)
  ///
  /// In de, this message translates to:
  /// **'Etwas ist schiefgelaufen. Bitte versuche es nochmal.'**
  String get verifyError;

  /// Passwort vergessen: E-Mail-Feld leer oder ungueltig (EmailValidator)
  ///
  /// In de, this message translates to:
  /// **'Bitte gib eine gültige E-Mail-Adresse ein.'**
  String get resetEmailInvalid;

  /// Passwort vergessen: neues Passwort zu kurz/zu lang (Backend: min 8, max 128)
  ///
  /// In de, this message translates to:
  /// **'Dein neues Passwort braucht 8 bis 128 Zeichen.'**
  String get resetPasswordLength;

  /// Passwort vergessen: 429 Tageslimit (10 falsche Codes)
  ///
  /// In de, this message translates to:
  /// **'Zu viele Fehlversuche heute. Bitte versuche es morgen erneut.'**
  String get resetDailyLimit;

  /// Passwort vergessen, Phase 1: Titel
  ///
  /// In de, this message translates to:
  /// **'Passwort vergessen?'**
  String get resetTitle;

  /// Passwort vergessen, Phase 1: Untertitel
  ///
  /// In de, this message translates to:
  /// **'Gib deine E-Mail-Adresse ein. Wir schicken dir einen Code, mit dem du ein neues Passwort festlegst.'**
  String get resetEmailSubtitle;

  /// Passwort vergessen, Phase 1: Button
  ///
  /// In de, this message translates to:
  /// **'Code senden'**
  String get resetSendButton;

  /// Passwort vergessen, Phase 2: Titel
  ///
  /// In de, this message translates to:
  /// **'Neues Passwort'**
  String get resetCodeTitle;

  /// Passwort vergessen, Phase 2: Untertitel mit der E-Mail-Adresse
  ///
  /// In de, this message translates to:
  /// **'Gib den Code ein, den wir an {email} geschickt haben, und wähle ein neues Passwort.'**
  String resetCodeSubtitle(String email);

  /// Passwort vergessen, Phase 2: Hint im Passwortfeld
  ///
  /// In de, this message translates to:
  /// **'Neues Passwort (mind. 8 Zeichen)'**
  String get resetNewPasswordHint;

  /// Passwort vergessen, Phase 2: Button
  ///
  /// In de, this message translates to:
  /// **'Passwort ändern'**
  String get resetButton;

  /// Profil: Überschrift der Profil-Ranking-Sektion
  ///
  /// In de, this message translates to:
  /// **'VOTING'**
  String get profileRankingTitle;

  /// Profil-Ranking: leer, eigenes Profil
  ///
  /// In de, this message translates to:
  /// **'Stell beim Posten einen Post ins Voting – deine Follower können ihn dann 7 Tage lang bewerten.'**
  String get profileRankingEmptyOwn;

  /// Profil-Ranking: leer, fremdes Profil
  ///
  /// In de, this message translates to:
  /// **'Noch keine Posts im Voting.'**
  String get profileRankingEmptyForeign;

  /// Profil-Ranking: Ladefehler
  ///
  /// In de, this message translates to:
  /// **'Voting konnte nicht geladen werden.'**
  String get profileRankingError;

  /// Profil-Ranking: Retry-Button nach Ladefehler
  ///
  /// In de, this message translates to:
  /// **'Erneut versuchen'**
  String get profileRankingRetry;

  /// Profil-Ranking-Eintrag: Bewertungszeit (7 Tage) läuft noch
  ///
  /// In de, this message translates to:
  /// **'läuft noch'**
  String get profileRankingActive;

  /// Profil-Ranking-Eintrag: Bewertungszeit vorbei
  ///
  /// In de, this message translates to:
  /// **'beendet'**
  String get profileRankingEnded;

  /// Profil-Ranking-Eintrag: Platzhalter-Text für Posts nur mit Bild
  ///
  /// In de, this message translates to:
  /// **'Foto'**
  String get profileRankingPhotoPost;

  /// Profil-Ranking: Button zum Nachladen der nächsten Seite
  ///
  /// In de, this message translates to:
  /// **'Mehr anzeigen'**
  String get profileRankingShowMore;

  /// Profil-Ranking: Karte im fremden Profil, offene Posts zum Bewerten
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Post wartet auf deine Bewertung} other{{count} Posts warten auf deine Bewertung}}'**
  String profileRankingRateCardTitle(int count);

  /// PROTOTYP A4e: Untertitel der Bewerten-Karte im Profil (Wasserpegel)
  ///
  /// In de, this message translates to:
  /// **'Zum Bewerten gedrückt halten'**
  String get profileRankingHoldHint;

  /// Profil-Ranking: Button auf der Karte, öffnet den Bewerten-Screen
  ///
  /// In de, this message translates to:
  /// **'Bewerten'**
  String get profileRankingRateButton;

  /// Bewerten-Screen (Profil-Ranking): Hinweis-Chip unter der Karte. Kein Wort 'Swipe'!
  ///
  /// In de, this message translates to:
  /// **'Doppeltipp = Gefällt mir'**
  String get profileRateHintLike;

  /// Bewerten-Screen (Profil-Ranking): Hinweis-Chip, Karte in beliebige Richtung wegwerfen. Kein Wort 'Swipe'!
  ///
  /// In de, this message translates to:
  /// **'Wegwerfen = Weiter'**
  String get profileRateHintSkip;

  /// Bewerten-Screen: End-Ansicht, Überschrift
  ///
  /// In de, this message translates to:
  /// **'Alles bewertet!'**
  String get profileRateDoneTitle;

  /// Bewerten-Screen: End-Ansicht, Text
  ///
  /// In de, this message translates to:
  /// **'Danke! Wie die Posts abschneiden, siehst du im Profil.'**
  String get profileRateDoneMessage;

  /// Bewerten-Screen: End-Ansicht, Button zurück ins Profil
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get profileRateDoneButton;

  /// Bewerten-Screen: Screenreader-Aktion auf der Karte (statt Doppeltipp)
  ///
  /// In de, this message translates to:
  /// **'Gefällt mir'**
  String get profileRateActionLike;

  /// Bewerten-Screen: Screenreader-Aktion auf der Karte (statt Wegwischen)
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get profileRateActionSkip;

  /// Bewerten-Screen: Snackbar, wenn ratePost fehlschlägt (Post wird hinten wieder angehängt)
  ///
  /// In de, this message translates to:
  /// **'Bewertung nicht gesendet – der Post kommt am Ende nochmal.'**
  String get profileRateFailed;

  /// Create-Post: Schalter, um den Post ins Profil-Ranking zu stellen
  ///
  /// In de, this message translates to:
  /// **'Ins Voting stellen'**
  String get createPostRankingTitle;

  /// Create-Post: Untertitel des Ranking-Schalters, wenn der Tagesplatz frei ist
  ///
  /// In de, this message translates to:
  /// **'7 Tage von deinen Followern bewertet · 1 Post pro Tag'**
  String get createPostRankingInfo;

  /// Create-Post: Untertitel des (ausgegrauten) Ranking-Schalters, wenn heute schon ein Post im Ranking ist
  ///
  /// In de, this message translates to:
  /// **'{hours, plural, =1{Heute schon vergeben · wieder frei in 1 Std.} other{Heute schon vergeben · wieder frei in {hours} Std.}}'**
  String createPostRankingTaken(int hours);

  /// Create-Post: Snackbar nach dem Posten, Post wurde ins Profil-Ranking gestellt
  ///
  /// In de, this message translates to:
  /// **'Dein Post ist jetzt im Voting 🎉'**
  String get createPostRankingOk;

  /// Create-Post: Snackbar, Post erstellt, aber Tagesplatz war schon weg (409, z. B. anderes Gerät)
  ///
  /// In de, this message translates to:
  /// **'Post ist online – heute ist aber schon ein Post im Voting.'**
  String get createPostRankingSlotTaken;

  /// Create-Post: Snackbar, Post erstellt, aber enterRanking fehlgeschlagen (Netz/Server)
  ///
  /// In de, this message translates to:
  /// **'Post ist online – ins Voting stellen hat nicht geklappt.'**
  String get createPostRankingFailed;

  /// Tagesranking: Hinweis auf der verdeckten Target-Karte (Tippen, nicht Halten)
  ///
  /// In de, this message translates to:
  /// **'Tippen zum Aufdecken'**
  String get rankingRevealTap;

  /// Tagesranking: Label auf der aufgedeckten Target-Karte, ueber dem @Namen
  ///
  /// In de, this message translates to:
  /// **'Heute bewertest du'**
  String get rankingRevealToday;

  /// Tagesranking: Chip auf der aufgedeckten Target-Karte, Anzahl der zu bewertenden Posts
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Post} other{{count} Posts}}'**
  String rankingRevealPosts(int count);

  /// Profil bearbeiten: EXIF-Strip/Dekodieren fehlgeschlagen
  ///
  /// In de, this message translates to:
  /// **'Bild konnte nicht verarbeitet werden'**
  String get editProfileImageProcessFailed;

  /// Profil bearbeiten: /users/upload fehlgeschlagen
  ///
  /// In de, this message translates to:
  /// **'Bild-Upload fehlgeschlagen. Versuch es erneut.'**
  String get editProfileImageUploadFailed;

  /// Profil bearbeiten: PUT /users/ fehlgeschlagen
  ///
  /// In de, this message translates to:
  /// **'Profil konnte nicht gespeichert werden. Versuch es erneut.'**
  String get editProfileSaveFailed;

  /// Profil bearbeiten: Screen-Titel
  ///
  /// In de, this message translates to:
  /// **'Profil bearbeiten'**
  String get editProfileTitle;

  /// Profil bearbeiten: Hinweis unter dem Avatar
  ///
  /// In de, this message translates to:
  /// **'Tippen, um dein Bild zu ändern'**
  String get editProfilePhotoHint;

  /// Profil bearbeiten: Label über dem Bio-Feld
  ///
  /// In de, this message translates to:
  /// **'DEINE STORY'**
  String get editProfileBioLabel;

  /// Profil bearbeiten: Label über dem Vibe-Grid
  ///
  /// In de, this message translates to:
  /// **'DEINE VIBES'**
  String get editProfileVibesLabel;

  /// Profil bearbeiten: Speichern-Button
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get editProfileSave;

  /// Profil bearbeiten: Dialog beim Verlassen mit ungespeicherten Änderungen
  ///
  /// In de, this message translates to:
  /// **'Änderungen verwerfen?'**
  String get editProfileDiscardTitle;

  /// Profil bearbeiten: Text im Verwerfen-Dialog
  ///
  /// In de, this message translates to:
  /// **'Deine Änderungen am Profil werden nicht gespeichert.'**
  String get editProfileDiscardMessage;

  /// Profil bearbeiten: Bestätigen im Verwerfen-Dialog
  ///
  /// In de, this message translates to:
  /// **'Verwerfen'**
  String get editProfileDiscardConfirm;

  /// Profil bearbeiten: Hinweis neben dem Vibes-Label
  ///
  /// In de, this message translates to:
  /// **'Wähle bis zu {max}'**
  String editProfileVibesHint(int max);

  /// App-Start ohne Server-Verbindung: Überschrift
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung'**
  String get offlineStartTitle;

  /// App-Start ohne Server-Verbindung: Erklärung, dass nichts verloren geht
  ///
  /// In de, this message translates to:
  /// **'Wir erreichen den Server gerade nicht. Deine Chats und ungesendeten Nachrichten bleiben auf deinem Gerät.'**
  String get offlineStartMessage;

  /// App-Start ohne Server-Verbindung: Button für neuen Versuch
  ///
  /// In de, this message translates to:
  /// **'ERNEUT VERSUCHEN'**
  String get offlineStartRetryButton;

  /// Chat: Screenreader-Text für das Uhr-Icon an einer noch nicht bestätigten Nachricht
  ///
  /// In de, this message translates to:
  /// **'Wird gesendet'**
  String get chatMessagePending;

  /// Chat: Überschrift im Sheet einer nicht gesendeten Nachricht (auch Screenreader-Text für das rote !)
  ///
  /// In de, this message translates to:
  /// **'Nicht gesendet'**
  String get chatMessageFailedTitle;

  /// Chat: Erklärung im Sheet einer nicht gesendeten Nachricht
  ///
  /// In de, this message translates to:
  /// **'Diese Nachricht konnte nicht zugestellt werden.'**
  String get chatMessageFailedBody;

  /// Chat: Aktion im Sheet, nicht gesendete Nachricht nochmal schicken
  ///
  /// In de, this message translates to:
  /// **'Erneut senden'**
  String get chatMessageRetry;

  /// Chat: Untertitel zu Erneut senden (kein Doppel beim Empfänger)
  ///
  /// In de, this message translates to:
  /// **'Kommt beim Empfänger höchstens einmal an'**
  String get chatMessageRetrySubtitle;

  /// Chat: Aktion im Sheet, nicht gesendete Nachricht entfernen
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get chatMessageDelete;

  /// Chat: Untertitel zu Löschen
  ///
  /// In de, this message translates to:
  /// **'Entfernt sie aus diesem Chat'**
  String get chatMessageDeleteSubtitle;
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
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
