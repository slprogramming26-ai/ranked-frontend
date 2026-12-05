// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'ranked';

  @override
  String get reportReasonSpam => 'Spam';

  @override
  String get reportReasonHarassment => 'Belästigung oder Mobbing';

  @override
  String get reportReasonInappropriate => 'Unangemessener Inhalt';

  @override
  String get reportReasonMisinformation => 'Falschinformation';

  @override
  String get reportReasonOther => 'Sonstiges';

  @override
  String get reportTitlePost => 'Post melden';

  @override
  String get reportTitleStory => 'Story melden';

  @override
  String get reportTitleComment => 'Kommentar melden';

  @override
  String get reportTitleUser => 'Profil melden';

  @override
  String get reportSuccessPost =>
      'Danke! Der Post wird dir nicht mehr angezeigt.';

  @override
  String get reportSuccessStory =>
      'Danke! Die Story wird dir nicht mehr angezeigt.';

  @override
  String get reportSuccessComment =>
      'Danke! Der Kommentar wird dir nicht mehr angezeigt.';

  @override
  String get reportSuccessUser => 'Danke! Wir schauen uns das an.';

  @override
  String get reportAlreadyPost => 'Du hast diesen Post bereits gemeldet.';

  @override
  String get reportAlreadyStory => 'Du hast diese Story bereits gemeldet.';

  @override
  String get reportAlreadyComment =>
      'Du hast diesen Kommentar bereits gemeldet.';

  @override
  String get reportAlreadyUser => 'Du hast dieses Profil bereits gemeldet.';

  @override
  String get reportDetailsHint => 'Was ist passiert? (optional)';

  @override
  String get reportSend => 'Senden';

  @override
  String get reportFailed => 'Melden fehlgeschlagen. Versuch es später erneut.';

  @override
  String get commentDeleteTitle => 'Kommentar löschen?';

  @override
  String get commentDeleteMessage => 'Der Kommentar wird endgültig entfernt.';

  @override
  String get commentDeleteConfirm => 'Löschen';

  @override
  String get commentDeleteFailed =>
      'Löschen fehlgeschlagen. Versuch es später erneut.';

  @override
  String get profileMenuReport => 'Melden';

  @override
  String get profileMenuModeration => 'Moderation';

  @override
  String profileBlocked(String name) {
    return '$name wurde blockiert.';
  }

  @override
  String get profileBlockFailed =>
      'Blockieren fehlgeschlagen. Versuch es erneut.';

  @override
  String get postDeleteFailed =>
      'Löschen fehlgeschlagen. Versuch es später erneut.';

  @override
  String get messengerGroupCreateFailed => 'Fehler beim Erstellen der Gruppe.';

  @override
  String get messengerJoinFailed =>
      'Beitritt fehlgeschlagen. Ist der Code noch gültig?';

  @override
  String get messengerJoinGroupTitle => 'Gruppe beitreten';

  @override
  String get messengerJoinGroupSubtitle => 'Mit Einladungs-Code einsteigen';

  @override
  String get messengerInviteCodeHint => 'Einladungs-Code';

  @override
  String get messengerCancel => 'Abbrechen';

  @override
  String get messengerJoin => 'Beitreten';

  @override
  String get messengerNewConversation => 'Neue Konversation';

  @override
  String get messengerStartChat => 'Chat starten';

  @override
  String get messengerStartChatSubtitle => 'User per Name suchen';

  @override
  String get messengerCreateGroup => 'Gruppe erstellen';

  @override
  String get messengerCreateGroupSubtitle => 'Neue Gruppe anlegen';

  @override
  String get messengerContactsTitle => 'Kontakte';

  @override
  String get messengerRequests => 'Anfragen';

  @override
  String get messengerGroupChat => 'Gruppenchat';

  @override
  String get messengerDirectMessage => 'Direktnachricht';

  @override
  String get messengerEmptyTitle => 'Keine Konversationen';

  @override
  String get messengerEmptyHint =>
      'Tipp auf das Stift-Symbol,\num einen Chat oder eine Gruppe zu starten.';

  @override
  String get messengerSearchUsernameHint => 'Username suchen';

  @override
  String get messengerMinChars => 'Mindestens 2 Zeichen eingeben';

  @override
  String get messengerSomethingWrong => 'Etwas ist schiefgelaufen.';

  @override
  String get messengerNoUsersFound => 'Keine User gefunden';

  @override
  String get chatRequestsWantsToWrite => 'Möchte dir schreiben';

  @override
  String get chatRequestsEmptyTitle => 'Alles erledigt';

  @override
  String get chatRequestsEmptyHint => 'Keine offenen Chat-Anfragen.';

  @override
  String get chatEncrypted => 'Ende-zu-Ende verschlüsselt';

  @override
  String get chatPostUnavailable => 'Post nicht verfügbar';

  @override
  String get chatUnknownUser => 'Unbekannt';

  @override
  String get chatGroupInvite => 'Gruppeneinladung';

  @override
  String chatInviteCode(int code) {
    return 'Code $code';
  }

  @override
  String get chatJoined => 'Beigetreten';

  @override
  String get chatMessageHint => 'Nachricht…';

  @override
  String get chatAcceptToReply =>
      'Nimm die Anfrage an, um antworten zu können.';

  @override
  String get chatDecline => 'Ablehnen';

  @override
  String get chatAccept => 'Annehmen';

  @override
  String get chatDeclineDialogTitle => 'Anfrage ablehnen?';

  @override
  String chatDeclineDialogBody(String username) {
    return 'Der Chat wird aus deiner Liste entfernt. Ohne Blockieren kann $username dir aber erneut eine Anfrage schicken.';
  }

  @override
  String get chatDeclineAndBlock => 'Ablehnen & blockieren';

  @override
  String get chatDeclined => 'Anfrage abgelehnt.';

  @override
  String chatDeclinedAndBlocked(String name) {
    return 'Anfrage abgelehnt und $name blockiert.';
  }

  @override
  String get chatDeclinedBlockFailed =>
      'Anfrage abgelehnt, Blockieren fehlgeschlagen.';

  @override
  String get chatEmptyTitle => 'Sag Hallo! 👋';

  @override
  String get chatEmptyHint =>
      'Noch keine Nachrichten.\nSchreib die erste und brich das Eis.';

  @override
  String chatInfoBlockTitle(String name) {
    return '$name blockieren?';
  }

  @override
  String get chatInfoBlockMessage =>
      'Ihr könnt einander keine Nachrichten mehr schreiben. Du kannst die Blockierung später wieder aufheben.';

  @override
  String get chatInfoBlock => 'Blockieren';

  @override
  String get chatInfoUnblock => 'Blockierung aufheben';

  @override
  String get chatInfoOpenProfile => 'Profil öffnen';

  @override
  String chatInfoLeaveTitle(String name) {
    return '$name verlassen?';
  }

  @override
  String get chatInfoLeaveMessage =>
      'Du bekommst keine neuen Nachrichten mehr aus dieser Gruppe. Mit einer Einladung kannst du jederzeit wieder beitreten.';

  @override
  String get chatInfoLeave => 'Verlassen';

  @override
  String get chatInfoMembers => 'Mitglieder';

  @override
  String get chatInfoInvite => 'Einladen';

  @override
  String get chatInfoLeaveGroup => 'Gruppe verlassen';

  @override
  String get chatInfoMembersLoadFailed =>
      'Mitglieder konnten nicht geladen werden.';

  @override
  String get chatInfoYou => 'Du';

  @override
  String get chatInfoRoleCreator => 'Gründer';

  @override
  String get chatInfoRoleAdmin => 'Admin';

  @override
  String get chatInfoMakeAdmin => 'Zum Admin machen';

  @override
  String get chatInfoRemoveAdmin => 'Als Admin entfernen';

  @override
  String get chatInfoTransfer => 'Gruppe übergeben';

  @override
  String get chatInfoKick => 'Aus Gruppe entfernen';

  @override
  String chatInfoKickTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String get chatInfoKickMessage =>
      'Die Person bekommt danach keine neuen Nachrichten mehr aus dieser Gruppe. Mit einer neuen Einladung kann sie wieder beitreten.';

  @override
  String get chatInfoKickConfirm => 'Entfernen';

  @override
  String chatInfoTransferTitle(String name) {
    return 'Gruppe an $name übergeben?';
  }

  @override
  String chatInfoTransferMessage(String name) {
    return '$name wird Gründer der Gruppe. Du bleibst als Admin dabei und kannst das nicht selbst rückgängig machen.';
  }

  @override
  String get chatInfoTransferConfirm => 'Übergeben';

  @override
  String chatInfoPromoted(String name) {
    return '$name ist jetzt Admin.';
  }

  @override
  String chatInfoDemoted(String name) {
    return '$name ist kein Admin mehr.';
  }

  @override
  String chatInfoKicked(String name) {
    return '$name wurde entfernt.';
  }

  @override
  String chatInfoTransferred(String name) {
    return '$name ist jetzt Gründer.';
  }

  @override
  String get chatInfoMemberActionOutdated =>
      'Das geht nicht mehr. Die Mitgliederliste wurde aktualisiert.';

  @override
  String get chatInfoMemberActionFailed =>
      'Hat nicht geklappt. Versuch es erneut.';

  @override
  String get chatInfoInviteCodeNote =>
      'Nur für begrenzte Zeit gültig. Wer den Code eingibt, tritt der Gruppe bei.';

  @override
  String get chatInfoShareInChat => 'Im Chat teilen';

  @override
  String get chatInfoCopyCode => 'Code kopieren';

  @override
  String get onboardingWelcomeTitle => 'Willkommen im\nPulse';

  @override
  String get onboardingWelcomeSubtitle =>
      'Posts, Stories und Chats mit deinen Leuten – so wie du es kennst.';

  @override
  String get onboardingWelcomeOptional =>
      'Ranking und Voting sind freiwillig. Pulse funktioniert auch komplett ohne.';

  @override
  String get onboardingWelcomeRankingLabel => 'RANKING · TÄGLICH';

  @override
  String get onboardingWelcomeRankingIntro =>
      'Du bewertest jeden Tag eine fremde Person.';

  @override
  String get onboardingWelcomeVotingLabel => 'VOTING · 7 TAGE';

  @override
  String get onboardingWelcomeVotingIntro =>
      'Deine Follower bewerten deine Posts.';

  @override
  String get onboardingWelcomeVotingTitle => 'Deine Follower voten';

  @override
  String get onboardingWelcomeVotingText =>
      'Gedrückt halten füllt das Herz – jeder Post 7 Tage lang.';

  @override
  String get onboardingWelcomeCompareRanking => 'Ranking: Du bewertest andere.';

  @override
  String get onboardingWelcomeCompareVoting =>
      'Voting: Andere bewerten deine Posts.';

  @override
  String get onboardingWelcomeScrollHint => 'Nach unten scrollen';

  @override
  String get onboardingVibeTitle => 'Was ist dein Vibe?';

  @override
  String get onboardingVibeSubtitle =>
      'Wähle bis zu 2 Pulse-Faktoren, die deinen Alltag ausmachen – oder gar keinen. Teile nur, was du teilen willst.';

  @override
  String get onboardingAboutMeTitle => 'Dein digitaler Pulse';

  @override
  String get onboardingAboutMeSubtitle =>
      'Lass andere deine Energie spüren. Das ist dein persönlicher Freundebuch-Eintrag.';

  @override
  String get onboardingAboutMeStoryLabel => 'DEINE STORY';

  @override
  String get onboardingAboutMeBioHint =>
      'Erzähl von dir, deinen Zielen oder was dich besonders macht ...';

  @override
  String get onboardingAgeTitle => 'Ein letzter Check';

  @override
  String get onboardingAgeSubtitle =>
      'Wie alt bist du? Wir fragen das nur einmal – dein Alter wird nie gespeichert.';

  @override
  String get onboardingAgeWarning =>
      'Ranked ist ab 16. Wir freuen uns, dich in ein paar Jahren wiederzusehen!';

  @override
  String get onboardingCredentialsTitle => 'Werde Teil vom';

  @override
  String get onboardingCredentialsSubtitle =>
      'Letzter Schritt – wähle deine Login-Daten und dein Profil geht live.';

  @override
  String get onboardingCredentialsEmailHint => 'E-Mail-Adresse';

  @override
  String get onboardingCredentialsUsernameHint => 'Username';

  @override
  String get onboardingCredentialsPasswordHint => 'Passwort';

  @override
  String onboardingCredentialsPasswordMin(int min) {
    return 'Mindestens $min Zeichen';
  }

  @override
  String onboardingCredentialsPasswordMax(int max) {
    return 'Höchstens $max Zeichen';
  }

  @override
  String get onboardingCredentialsLegal =>
      'Mit der Registrierung stimmst du unseren Community-Richtlinien zu';

  @override
  String get onboardingNextButton => 'Weiter';

  @override
  String get onboardingCreateButton => 'Account erstellen';

  @override
  String onboardingStepProgress(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get onboardingLoadingSetup => 'Dein Account wird eingerichtet';

  @override
  String get onboardingLoadingCreating => 'Account wird erstellt ...';

  @override
  String get onboardingLoadingSigning => 'Du wirst angemeldet ...';

  @override
  String get onboardingLoadingSecuring => 'Deine Chats werden gesichert ...';

  @override
  String get onboardingLoadingUploading => 'Dein Foto wird hochgeladen ...';

  @override
  String get onboardingLoadingAlmost => 'Fast geschafft ...';

  @override
  String get onboardingImageProcessError =>
      'Dein Profilbild konnte nicht verarbeitet werden — du kannst es später im Profil nachtragen.';

  @override
  String get onboardingLoginFailedAuto =>
      'Dein Konto wurde erstellt, aber der automatische Login hat nicht geklappt. Bitte melde dich auf der Login-Seite an.';

  @override
  String get loginWelcome => 'Willkommen zurück';

  @override
  String get loginSubtitle => 'Der Pulse wartet auf dich.';

  @override
  String get loginEmailLabel => 'E-Mail-Adresse';

  @override
  String get loginPasswordLabel => 'Passwort';

  @override
  String get loginForgotPassword => 'Passwort vergessen?';

  @override
  String get loginButton => 'Zum Feed einloggen';

  @override
  String get loginNoAccount => 'Neu bei Ranked?';

  @override
  String get loginSignUp => 'Registrieren';

  @override
  String get loginInvalidCredentials => 'Ungültige E-Mail oder Passwort';

  @override
  String get loginAborted => 'Anmeldung abgebrochen.';

  @override
  String get loginServerError =>
      'Verbindung zum Server fehlgeschlagen. Bitte versuche es nochmal.';

  @override
  String get postCommentSectionTitle => 'Kommentare';

  @override
  String get postCommentsLoadError => 'Kommentare konnten nicht geladen werden';

  @override
  String get postBeFirstToPulse => 'Sei der Erste, um zu pulsieren!';

  @override
  String get postCommentHint => 'Schreib einen Kommentar …';

  @override
  String get postEditButton => 'Post bearbeiten';

  @override
  String get postDeleteButton => 'Post löschen';

  @override
  String get postReportButton => 'Post melden';

  @override
  String get shareMessengerNotReady =>
      'Messenger nicht bereit — bitte kurz warten und erneut versuchen.';

  @override
  String get shareSheetTitle => 'Teilen';

  @override
  String get shareNoChats => 'Noch keine Chats zum Teilen.';

  @override
  String get shareCopyLink => 'Link kopieren';

  @override
  String get shareLinkCopied => 'Link kopiert';

  @override
  String shareSentTo(String username) {
    return 'An $username gesendet!';
  }

  @override
  String get feedLocationSaveError => 'Ort konnte nicht gespeichert werden';

  @override
  String get feedForYou => 'Für dich';

  @override
  String get feedLocal => 'Lokal';

  @override
  String get feedNoLocationTitle => 'Kein Ort gesetzt';

  @override
  String get feedNoPostsTitle => 'Noch nichts los hier';

  @override
  String get feedChooseLocationHint =>
      'Wähle deinen Ort, um Posts aus deiner Umgebung zu sehen.';

  @override
  String get feedNoPostsHint =>
      'An deinem Ort wurde noch nichts gepostet — sei die/der Erste!';

  @override
  String get feedChooseLocation => 'Ort wählen';

  @override
  String get storyRowYourPulse => 'Dein Pulse';

  @override
  String get createPostTitle => 'Neuer Post';

  @override
  String get createPostSubmit => 'Posten';

  @override
  String get createPostTitleHint => 'Titel';

  @override
  String get createPostContentHint => 'Was gibt\'s Neues?';

  @override
  String get createPostGallery => 'Galerie';

  @override
  String get createPostCamera => 'Kamera';

  @override
  String get createPostRemoveImage => 'Bild entfernen';

  @override
  String get createPostCategory => 'Kategorie';

  @override
  String get createPostCategoryProductivity => 'Produktivität';

  @override
  String get createPostCategoryCreativity => 'Kreativität';

  @override
  String get createPostCategoryEngagement => 'Engagement';

  @override
  String get createPostLocationOnlyThisPost => 'Nur für diesen Post';

  @override
  String get createPostLocationYours => 'Dein Standort';

  @override
  String get createPostLocationAdd => 'Optional hinzufügen';

  @override
  String get createPostLocationNone => 'Kein Standort';

  @override
  String get createPostLocationReset => 'Zurück zu deinem Standort';

  @override
  String get createPostSendingTitle => 'Dein Post geht raus';

  @override
  String get createPostSendingUpload => 'Bild wird hochgeladen...';

  @override
  String get createPostSendingCreate => 'Post wird erstellt...';

  @override
  String get createPostSendingAlmost => 'Gleich geschafft...';

  @override
  String get locationPickerTitle => 'Ort wählen';

  @override
  String get locationSearchHint => 'Stadt suchen …';

  @override
  String get locationSearchStartHint => 'Tippe, um deine Stadt zu suchen';

  @override
  String get locationNotFound =>
      'Keinen Ort gefunden — probier eine andere Schreibweise';

  @override
  String get rankingOptinTitle => 'MACH MIT BEIM\nRANKING';

  @override
  String get rankingOptinSubtitle => 'Bewerten. Bewertet werden. Aufsteigen.';

  @override
  String get rankingOptinStep1Title => 'Bewerte täglich eine Person';

  @override
  String get rankingOptinStep1Text => 'Like oder Nope – Post für Post.';

  @override
  String get rankingOptinStep2Title => 'Werde selbst bewertet';

  @override
  String get rankingOptinStep2Text => 'Jedes Like bringt dir Punkte.';

  @override
  String get rankingOptinStep3Title => 'Steig auf';

  @override
  String get rankingOptinStep3Text =>
      'Jeden Tag ein neues Leaderboard – dazu XP und Ligen.';

  @override
  String get rankingOptinProfileHint =>
      'Voting für deine Posts? Das stellst du beim Posten ein.';

  @override
  String get votingStageDays => '7 TAGE';

  @override
  String get votingExplainerTitle => 'So funktioniert Voting';

  @override
  String get votingExplainerStep1 =>
      'Stell beim Posten einen Post ins Voting – einen pro Tag.';

  @override
  String get votingExplainerStep2 =>
      'Deine Follower halten gedrückt und füllen damit das ♥.';

  @override
  String get votingExplainerStep3 =>
      'Nach 7 Tagen ist Schluss – das Ergebnis bleibt in deinem Profil.';

  @override
  String get votingExplainerDiffTitle => 'Anders als das Ranking';

  @override
  String get votingExplainerDiffText =>
      'Beim Ranking bewertest du jeden Tag eine fremde Person. Beim Voting bewerten deine Follower deine Posts.';

  @override
  String get votingExplainerOk => 'Verstanden';

  @override
  String get votingInfoTooltip => 'Was ist Voting?';

  @override
  String get rankingOptinButton => 'AKTIVIEREN';

  @override
  String get rankingStatsHeader => 'DEINE STATS';

  @override
  String get rankingPointsToday => 'PUNKTE HEUTE';

  @override
  String get rankingStreakLabel => 'DEIN STREAK';

  @override
  String get rankingEvaluatingLabel => 'DU BEWERTEST';

  @override
  String get rankingYourBadge => 'DU';

  @override
  String get rankingNoPointsHeadline => 'Noch keine Punkte heute';

  @override
  String get rankingNoPointsSubline => 'Poste, um bewertet zu werden';

  @override
  String get rankingLeadingHeadline => 'Du führst heute!';

  @override
  String get rankingLeadingSubline => 'Verteidge deinen Platz';

  @override
  String rankingMyRank(int rank) {
    return 'Platz #$rank';
  }

  @override
  String get rankingEmptyLeaderboard => 'Noch keine Rankings heute';

  @override
  String get rankingAlreadyRankedButton => 'HEUTE SCHON GEWERTET';

  @override
  String get rankingGetPartnerButton => 'FINDE DEINEN RANKING-PARTNER';

  @override
  String get rankingNoParticipants =>
      'Aktuell keine Teilnehmer zum Bewerten verfügbar.';

  @override
  String get rankingSwipeLike => 'LIKE';

  @override
  String get rankingSwipeNope => 'NOPE';

  @override
  String get rankingResultLabel => 'PUNKTE VERGEBEN';

  @override
  String get rankingResultDone => 'FERTIG';

  @override
  String get rankingAlreadyVotedHeadline => 'BEREITS\nGEWERTET';

  @override
  String get rankingErrorHeadline => 'FEHLER';

  @override
  String get rankingAlreadyVotedMessage =>
      'Du hast heute schon abgestimmt.\nMorgen bist du wieder dran!';

  @override
  String get rankingErrorMessage =>
      'Etwas ist schiefgelaufen. Versuch es später nochmal.';

  @override
  String get rankingBackButton => 'ZURÜCK';

  @override
  String get rankingLimitReachedHeadline => 'FÜR HEUTE\nFERTIG';

  @override
  String get rankingLimitReachedMessage =>
      'Heute ist kein weiteres Ranking möglich.\nMorgen bist du wieder dran!';

  @override
  String get rankingOfflineMessage =>
      'Keine Verbindung zum Server. Prüf dein Internet und versuch es nochmal.';

  @override
  String get rankingRetryButton => 'ERNEUT VERSUCHEN';

  @override
  String get rankingTargetGone =>
      'Dieses Ranking ist nicht mehr verfügbar, wir laden ein neues.';

  @override
  String get profileNoActivity =>
      'Noch keine Aktivität — sobald dich jemand bewertet, steht es hier.';

  @override
  String get profileActivityRated => 'Du wurdest bewertet';

  @override
  String get profileActivityDefault => 'Neue Aktivität';

  @override
  String profileActivityRatedSubtitle(int points) {
    return '+$points Punkte von der Community erhalten';
  }

  @override
  String get profileLeagueMaxReached => 'Höchste Liga erreicht';

  @override
  String profileLeagueProgress(int xp, String next) {
    return 'Noch $xp XP bis $next';
  }

  @override
  String get profileFollow => 'Folgen';

  @override
  String get profileFollowing => 'Gefolgt';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsSectionAppearance => 'DARSTELLUNG';

  @override
  String get settingsDarkMode => 'Dark Mode';

  @override
  String get settingsDarkModeSubtitle => 'Dunkles Erscheinungsbild';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLanguageSystem => 'Systemsprache';

  @override
  String get settingsLanguageSystemHint => 'Folgt der Sprache deines Handys';

  @override
  String get settingsSectionProfile => 'PROFIL';

  @override
  String get settingsLocation => 'Standort';

  @override
  String get settingsLocationLoading => 'Wird geladen …';

  @override
  String get settingsLocationNotSet => 'Kein Ort gesetzt';

  @override
  String get settingsRemoveLocation => 'Standort entfernen';

  @override
  String get settingsLocationFailed => 'Ort konnte nicht gespeichert werden.';

  @override
  String get settingsClearLocationTitle => 'Standort entfernen?';

  @override
  String get settingsClearLocationMessage =>
      'Ohne Standort kannst du den lokalen Feed nicht nutzen, bis du wieder einen Ort waehlst.';

  @override
  String get settingsClearLocationButton => 'Entfernen';

  @override
  String get settingsClearLocationError =>
      'Entfernen fehlgeschlagen. Bitte erneut versuchen.';

  @override
  String get settingsSectionPrivacy => 'PRIVATSPHÄRE';

  @override
  String get settingsBlockedAccounts => 'Blockierte Konten';

  @override
  String get settingsBlockedAccountsSubtitle =>
      'Blockierungen ansehen und aufheben';

  @override
  String get settingsSectionData => 'DATEN & PERSONALISIERUNG';

  @override
  String get settingsPersonalized => 'Personalisierter Feed';

  @override
  String get settingsPersonalizedSubtitle =>
      'Feed und Tagesranking passen sich deinen Interessen an';

  @override
  String get settingsImpressions => 'Nutzungsdaten teilen';

  @override
  String get settingsImpressionsSubtitle =>
      'Welche Posts du wie lange ansiehst – hilft, Empfehlungen zu verbessern';

  @override
  String get settingsImpressionsOffTitle => 'Nutzungsdaten nicht mehr teilen?';

  @override
  String get settingsImpressionsOffMessage =>
      'Bereits gesammelte Nutzungsdaten werden gelöscht. Du kannst das jederzeit wieder einschalten.';

  @override
  String get settingsImpressionsOffButton => 'Ausschalten & löschen';

  @override
  String get settingsPrivacyToggleFailed =>
      'Einstellung konnte nicht gespeichert werden.';

  @override
  String get blockedTitle => 'Blockierte Konten';

  @override
  String get blockedEmpty => 'Du hast niemanden blockiert.';

  @override
  String get blockedLoadFailed => 'Die Liste konnte nicht geladen werden.';

  @override
  String get blockedRetry => 'Erneut versuchen';

  @override
  String blockedSince(String date) {
    return 'Blockiert am $date';
  }

  @override
  String get blockedUnblock => 'Aufheben';

  @override
  String blockedUnblockTitle(String name) {
    return '$name nicht mehr blockieren?';
  }

  @override
  String blockedUnblockMessage(String name) {
    return '$name kann dir dann wieder schreiben und deine Inhalte sehen.';
  }

  @override
  String blockedUnblocked(String name) {
    return '$name ist nicht mehr blockiert.';
  }

  @override
  String get blockedUnblockFailed =>
      'Aufheben fehlgeschlagen. Versuch es erneut.';

  @override
  String get settingsSectionLegal => 'RECHTLICHES';

  @override
  String get settingsPrivacy => 'Datenschutz (DSGVO)';

  @override
  String get settingsPrivacySubtitle => 'Wie wir mit deinen Daten umgehen';

  @override
  String get settingsSectionAccount => 'KONTO';

  @override
  String get settingsLogout => 'Abmelden';

  @override
  String get settingsDeleteAccount => 'Account löschen';

  @override
  String get settingsLogoutTitle => 'Abmelden?';

  @override
  String get settingsLogoutMessage => 'Du wirst von diesem Gerät abgemeldet.';

  @override
  String get settingsLogoutUnsentTitle => 'Nachrichten gehen verloren';

  @override
  String settingsLogoutUnsentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Nachrichten noch nicht gesendet',
      one: '1 Nachricht noch nicht gesendet',
    );
    return '$_temp0';
  }

  @override
  String settingsLogoutUnsentHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Beim Abmelden werden sie endgültig gelöscht. Bleib angemeldet, bis sie gesendet sind.',
      one:
          'Beim Abmelden wird sie endgültig gelöscht. Bleib angemeldet, bis sie gesendet ist.',
    );
    return '$_temp0';
  }

  @override
  String get settingsLogoutAnyway => 'Trotzdem abmelden';

  @override
  String get settingsDeleteAccountTitle => 'Account löschen?';

  @override
  String get settingsDeleteAccountMessage =>
      'Dein Account, alle Posts, Votes und Kommentare werden dauerhaft gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String get settingsDeleteAccountButton => 'Endgültig löschen';

  @override
  String get settingsDeleteFailed =>
      'Löschen fehlgeschlagen. Bitte später erneut versuchen.';

  @override
  String get settingsCancelButton => 'Abbrechen';

  @override
  String get settingsDsgvoTitle => 'Datenschutz';

  @override
  String get searchClearHistoryTitle => 'Suchverlauf löschen?';

  @override
  String get searchClearHistoryMessage =>
      'Dies entfernt alle kürzlichen Suchen von diesem Gerät.';

  @override
  String get searchCancelButton => 'Abbrechen';

  @override
  String get searchClearButton => 'Löschen';

  @override
  String get searchPlaceholder => 'Nutzer suchen';

  @override
  String get searchNoUsersFound => 'Keine Nutzer gefunden';

  @override
  String get searchMinCharacters => 'Mindestens 2 Zeichen eintippen';

  @override
  String get searchHistoryRecent => 'Kürzlich';

  @override
  String get searchHistoryEmpty => 'Keine kürzlichen Suchen';

  @override
  String get searchHistoryEmptyMessage =>
      'Erkunde die App – deine letzten Suchen\nwerden hier angezeigt.';

  @override
  String get keyRestoreTitle => 'Chats wiederherstellen';

  @override
  String get keyRestoreMessage =>
      'Deine Chats wurden mit einem anderen Passwort gesichert. Gib dein vorheriges Passwort ein, um sie wiederherzustellen.';

  @override
  String get keyRestorePasswordLabel => 'Vorheriges Passwort';

  @override
  String get keyRestoreWrongPassword =>
      'Das Passwort passt nicht. Versuch es nochmal.';

  @override
  String get keyRestoreButton => 'Wiederherstellen';

  @override
  String get keyRestoreCancelButton => 'Abbrechen';

  @override
  String get keyRestoreForgotPassword =>
      'Passwort vergessen? Chats zurücksetzen';

  @override
  String get keyRestoreResetTitle => 'Chats zurücksetzen?';

  @override
  String get keyRestoreResetMessage =>
      'Das lässt sich nicht rückgängig machen. Bitte lies kurz, was passiert:';

  @override
  String get keyRestoreResetConsequence1 =>
      'Deine bisherigen Nachrichten sind auf allen Geräten nicht mehr lesbar.';

  @override
  String get keyRestoreResetConsequence2 =>
      'Andere angemeldete Geräte werden abgemeldet.';

  @override
  String get keyRestoreResetConsequence3 =>
      'Neue Chats funktionieren ganz normal.';

  @override
  String get keyRestoreResetButton => 'Chats zurücksetzen';

  @override
  String get appDraftRestoreTitle => 'Entwurf wiederherstellen?';

  @override
  String get appDraftRestoreMessage => 'Du hast einen unfertigen Post.';

  @override
  String get appDraftDiscardButton => 'Verwerfen';

  @override
  String get appDraftRestoreButton => 'Wiederherstellen';

  @override
  String get storyDeleteFailedSnackbar => 'Story konnte nicht gelöscht werden';

  @override
  String get storyYourStory => 'Deine Story';

  @override
  String get storyDeleteTitle => 'Story löschen';

  @override
  String get storyDeleteCancel => 'Abbrechen';

  @override
  String get storyProcessingError => 'Bild konnte nicht verarbeitet werden';

  @override
  String get storyUploadError => 'Story-Upload fehlgeschlagen';

  @override
  String get storyCreateTitle => 'Neue Story';

  @override
  String get storyPickHint => 'Foto aufnehmen oder aus der Galerie wählen';

  @override
  String get storyVisibleTime => '24H sichtbar';

  @override
  String get storySourceGallery => 'Galerie';

  @override
  String get storySourceCamera => 'Kamera';

  @override
  String get storyUploadingButton => 'Wird geteilt...';

  @override
  String get storyShareButton => 'Teilen';

  @override
  String get storyPreviewTitle => 'Vorschau';

  @override
  String get suspendedTitle => 'Konto gesperrt';

  @override
  String suspendedUntil(String date) {
    return 'Dein Konto ist bis $date gesperrt.';
  }

  @override
  String get suspendedPermanent => 'Dein Konto ist dauerhaft gesperrt.';

  @override
  String get suspendedReasonLabel => 'GRUND';

  @override
  String get suspendedHint =>
      'Danach kannst du dich wieder ganz normal anmelden.';

  @override
  String get suspendedBack => 'Zurück zum Login';

  @override
  String get suspendedDelete => 'Konto löschen';

  @override
  String get suspendedDeleteTitle => 'Konto endgültig löschen?';

  @override
  String get suspendedDeleteMessage =>
      'Dein Konto, alle Posts, Votes, Kommentare und Chats werden dauerhaft gelöscht. Das lässt sich nicht rückgängig machen. Bestätige mit deinen Login-Daten.';

  @override
  String get suspendedDeleteConfirm => 'Endgültig löschen';

  @override
  String get suspendedDeleteCancel => 'Abbrechen';

  @override
  String get suspendedDeleteTooMany =>
      'Zu viele Versuche. Warte kurz und versuch es dann nochmal.';

  @override
  String get suspendedDeleteFailed =>
      'Löschen fehlgeschlagen. Bitte später erneut versuchen.';

  @override
  String get suspendedDeleted => 'Dein Konto wurde gelöscht.';

  @override
  String get settingsSectionModeration => 'MODERATION';

  @override
  String get settingsModeration => 'Moderation';

  @override
  String get settingsModerationSubtitle => 'Meldungen prüfen';

  @override
  String get moderationTitle => 'Moderation';

  @override
  String get moderationTabReports => 'Meldungen';

  @override
  String get moderationTabAudit => 'Protokoll';

  @override
  String get moderationFilterPending => 'Offen';

  @override
  String get moderationFilterDismissed => 'Abgelehnt';

  @override
  String get moderationFilterActionTaken => 'Erledigt';

  @override
  String get moderationEmptyPending => 'Keine offenen Meldungen. Alles sauber!';

  @override
  String get moderationEmptyDismissed => 'Noch keine abgelehnten Meldungen.';

  @override
  String get moderationEmptyActionTaken => 'Noch keine erledigten Meldungen.';

  @override
  String get moderationLoadFailed =>
      'Die Meldungen konnten nicht geladen werden.';

  @override
  String get moderationRetry => 'Erneut versuchen';

  @override
  String moderationReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Meldungen',
      one: '1 Meldung',
    );
    return '$_temp0';
  }

  @override
  String moderationLastReported(String date) {
    return 'zuletzt $date';
  }

  @override
  String get moderationBanned => 'Gesperrt';

  @override
  String get moderationBannedPermanent => 'Dauerhaft gesperrt';

  @override
  String get moderationContentDeleted =>
      'Vom User gelöscht – Stand beim Melden';

  @override
  String get moderationNoPreview => 'Keine Vorschau verfügbar';

  @override
  String moderationShowDetails(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Anmerkungen anzeigen',
      one: '1 Anmerkung anzeigen',
    );
    return '$_temp0';
  }

  @override
  String get moderationHideDetails => 'Anmerkungen ausblenden';

  @override
  String get moderationDismiss => 'Kein Verstoß';

  @override
  String get moderationTakeAction => 'Eingreifen';

  @override
  String get moderationActionSheetTitle => 'Was möchtest du tun?';

  @override
  String get moderationActionRemoveHint =>
      'Für alle ausgeblendet. Die Meldungen gelten damit als erledigt.';

  @override
  String get moderationActionRemovePictureHint =>
      'Name und Bio bleiben. Die Meldungen bleiben offen.';

  @override
  String get moderationActionBanHint =>
      'Die Person wird abgemeldet und kann sich bis zum Ende der Sperre nicht anmelden. Die Meldungen bleiben offen.';

  @override
  String get moderationActionMarkDoneHint =>
      'Z. B. wenn es schon anders geklärt ist. Die Karte wandert zu „Erledigt“.';

  @override
  String get moderationActionRestricted =>
      'Gleicher oder höherer Rang als du. Du kannst die Meldungen nur als erledigt markieren.';

  @override
  String get moderationMarkDone => 'Nur als erledigt markieren';

  @override
  String get moderationResolveFailed =>
      'Konnte nicht gespeichert werden. Versuch es nochmal.';

  @override
  String get moderationRemoveTitlePost => 'Beitrag entfernen';

  @override
  String get moderationRemoveTitleComment => 'Kommentar entfernen';

  @override
  String get moderationRemoveTitleStory => 'Story entfernen';

  @override
  String get moderationRemoveTitleProfilePicture => 'Profilbild entfernen';

  @override
  String get moderationRemoveReasonLabel => 'Grund';

  @override
  String get moderationRemoveDetailsHint =>
      'Begründung für die Person (optional)';

  @override
  String get moderationRemoveHint =>
      'Für alle sofort ausgeblendet. Ein Admin kann es 180 Tage lang wiederherstellen.';

  @override
  String get moderationRemoveConfirm => 'Entfernen';

  @override
  String moderationBanTitle(String username) {
    return '$username sperren';
  }

  @override
  String get moderationBanDurationLabel => 'Dauer';

  @override
  String moderationBanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get moderationBanPermanent => 'Dauerhaft';

  @override
  String get moderationBanReasonLabel => 'Begründung';

  @override
  String get moderationBanReasonHint =>
      'Die Person sieht diesen Text beim Login';

  @override
  String get moderationBanHintNew => 'Die Person wird sofort abgemeldet.';

  @override
  String get moderationBanHintReplace => 'Ersetzt die laufende Sperre.';

  @override
  String get moderationBanConfirm => 'Sperren';

  @override
  String get moderationUnban => 'Entsperren';

  @override
  String moderationUserBanned(String username) {
    return '$username wurde gesperrt';
  }

  @override
  String get moderationForbidden => 'Dafür fehlt dir die Berechtigung';

  @override
  String get moderationActionFailed =>
      'Aktion fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String moderationUnbanTitle(String username) {
    return '$username entsperren?';
  }

  @override
  String get moderationUnbanMessage =>
      'Die Person kann sich sofort wieder anmelden.';

  @override
  String moderationUserUnbanned(String username) {
    return '$username wurde entsperrt';
  }

  @override
  String get moderationContentRemoved => 'Inhalt entfernt';

  @override
  String get moderationPictureRemoved =>
      'Profilbild entfernt. Die Meldungen bleiben offen.';

  @override
  String get accountStatusTitle => 'Kontostatus';

  @override
  String get accountStatusEmpty => 'Gegen dich liegen keine Maßnahmen vor.';

  @override
  String get accountStatusLoadFailed =>
      'Dein Kontostatus konnte nicht geladen werden.';

  @override
  String get accountStatusRemovedPost => 'Beitrag entfernt';

  @override
  String get accountStatusRemovedComment => 'Kommentar entfernt';

  @override
  String get accountStatusRemovedStory => 'Story entfernt';

  @override
  String get accountStatusRemovedPicture => 'Profilbild entfernt';

  @override
  String accountStatusBanned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Konto für $count Tage gesperrt',
      one: 'Konto für 1 Tag gesperrt',
    );
    return '$_temp0';
  }

  @override
  String get accountStatusBannedPermanent => 'Konto dauerhaft gesperrt';

  @override
  String get accountStatusRestored => 'Wiederhergestellt';

  @override
  String get accountStatusReasonLabel => 'Grund';

  @override
  String get accountStatusNoteLabel => 'Hinweis der Moderation';

  @override
  String get accountStatusSnapshotLabel => 'Dein Inhalt';

  @override
  String get settingsAccountStatusSubtitle => 'Entfernte Inhalte und Sperren';

  @override
  String get profileActivityContentRemoved => 'Inhalt entfernt';

  @override
  String get profileActivityContentRestored => 'Inhalt wiederhergestellt';

  @override
  String get profileActivityModerationSubtitle => 'Tippe für Details';

  @override
  String accountStatusLifted(String date) {
    return 'Vorzeitig aufgehoben am $date';
  }

  @override
  String get profileActivityAccountUnbanned => 'Sperre aufgehoben';

  @override
  String get userDetailTitle => 'Account';

  @override
  String get userDetailForbidden =>
      'Diesen Account darfst du nicht moderieren.';

  @override
  String get userDetailNotFound => 'Diesen Account gibt es nicht mehr.';

  @override
  String get userDetailLoadFailed => 'Der Account konnte nicht geladen werden.';

  @override
  String get userDetailRoleUser => 'User';

  @override
  String get userDetailRoleModerator => 'Moderator';

  @override
  String get userDetailRoleAdmin => 'Admin';

  @override
  String userDetailMemberSince(String date) {
    return 'Mitglied seit $date';
  }

  @override
  String userDetailBannedUntil(String date) {
    return 'Gesperrt bis $date';
  }

  @override
  String get userDetailReportsPending => 'Offene Meldungen';

  @override
  String get userDetailReportsTotal => 'Meldungen gesamt';

  @override
  String get userDetailRecentActions => 'Letzte Maßnahmen';

  @override
  String get userDetailNoActions => 'Noch keine Maßnahmen.';

  @override
  String get userDetailLogBan => 'Konto gesperrt';

  @override
  String get userDetailLogUnban => 'Sperre aufgehoben';

  @override
  String get userDetailLogDismissed => 'Meldungen abgelehnt';

  @override
  String get userDetailLogResolved => 'Meldungen erledigt';

  @override
  String userDetailLogRoleChange(String oldRole, String newRole) {
    return 'Rolle geändert: $oldRole → $newRole';
  }

  @override
  String get userDetailLogRestored => 'Inhalt wiederhergestellt';

  @override
  String get userDetailLogUnknown => 'Unbekannte Aktion';

  @override
  String userDetailLogBy(String username) {
    return 'von $username';
  }

  @override
  String get userDetailLogDeletedModerator => 'von gelöschtem Account';

  @override
  String get userDetailLogSnapshotLabel => 'Inhalt';

  @override
  String auditLogAgainst(String username) {
    return 'gegen $username';
  }

  @override
  String get auditEmpty => 'Noch keine Moderations-Aktionen.';

  @override
  String get auditEmptyFiltered => 'Keine Einträge für diesen Filter.';

  @override
  String get auditRestore => 'Wiederherstellen';

  @override
  String get auditRestoreTitle => 'Inhalt wiederherstellen?';

  @override
  String get auditRestoreMessage =>
      'Der Inhalt ist danach wieder für alle sichtbar. Die Person wird benachrichtigt.';

  @override
  String get auditRestored => 'Wiederhergestellt';

  @override
  String get auditRestoredNoLocation =>
      'Wiederhergestellt, aber ohne Ort (der Ort existiert nicht mehr)';

  @override
  String get auditRestoreGone =>
      'Nicht mehr wiederherstellbar: schon wiederhergestellt oder die Frist ist abgelaufen';

  @override
  String get auditRestoreConflictComment =>
      'Der Post zu diesem Kommentar existiert nicht mehr. Stell zuerst den Post wieder her.';

  @override
  String get auditRestoreConflictStory =>
      'Die Story ist inzwischen abgelaufen.';

  @override
  String get auditRestoreConflictPicture =>
      'Die Person hat inzwischen ein neues Profilbild hochgeladen.';

  @override
  String get auditRestoreConflict =>
      'Dieser Inhalt kann nicht wiederhergestellt werden.';

  @override
  String get auditRestoreForbidden =>
      'Diese Person darfst du nicht moderieren.';

  @override
  String get auditRestoreFailed => 'Wiederherstellen fehlgeschlagen';

  @override
  String get auditFilterAll => 'Alle';

  @override
  String get auditFilterBans => 'Sperren';

  @override
  String get auditFilterRemovals => 'Entfernt';

  @override
  String get auditFilterResolved => 'Meldungen';

  @override
  String get auditFilterRoles => 'Rollen';

  @override
  String get auditFilterRestored => 'Wiederhergestellt';

  @override
  String get auditLogDeletedTarget => 'gegen gelöschten Account';

  @override
  String get userDetailChangeRole => 'Rolle ändern';

  @override
  String userDetailRoleChanged(String username, String role) {
    return '$username ist jetzt $role';
  }

  @override
  String roleSheetTitle(String username) {
    return 'Rolle von $username';
  }

  @override
  String get roleSheetUserHint => 'Normaler Account ohne Moderationsrechte.';

  @override
  String get roleSheetModeratorHint =>
      'Prüft Meldungen, entfernt Inhalte und sperrt bis zu 30 Tage.';

  @override
  String get roleSheetCurrent => 'Aktuell';

  @override
  String get roleSheetBannedHint =>
      'Gesperrte Accounts können nicht befördert werden.';

  @override
  String get roleSheetReasonLabel => 'Begründung (optional)';

  @override
  String get roleSheetReasonHint => 'Erscheint im Moderations-Protokoll';

  @override
  String messengerGroupCreated(String name) {
    return '„$name“ wurde erstellt!';
  }

  @override
  String get messengerGroupPictureFailed =>
      'Gruppe erstellt, aber das Bild konnte nicht hochgeladen werden. Du kannst es in den Gruppen-Infos nachholen.';

  @override
  String get createGroupTitle => 'Neue Gruppe';

  @override
  String get createGroupNameHint => 'Gruppenname (optional)';

  @override
  String get createGroupSubmit => 'Erstellen';

  @override
  String messengerGroupJoined(String name) {
    return '„$name“ beigetreten!';
  }

  @override
  String get chatInfoPictureProcessFailed =>
      'Bild konnte nicht verarbeitet werden.';

  @override
  String get chatInfoPictureOnlyCreator =>
      'Nur Gründer und Admins können das Bild ändern.';

  @override
  String get chatInfoPictureUploadFailed =>
      'Upload fehlgeschlagen. Versuch es erneut.';

  @override
  String get chatInfoPictureUpdated => 'Gruppenbild aktualisiert.';

  @override
  String get chatInfoRenameTitle => 'Gruppe umbenennen';

  @override
  String get chatInfoRenameHint => 'Gruppenname';

  @override
  String get chatInfoRenameSave => 'Speichern';

  @override
  String chatInfoRenamed(String name) {
    return 'Gruppe heißt jetzt „$name“.';
  }

  @override
  String get chatInfoInviteCodeFailed =>
      'Code konnte nicht erstellt werden. Versuch es erneut.';

  @override
  String get chatInfoLeftGroup => 'Du hast die Gruppe verlassen.';

  @override
  String get chatInfoLeaveFailed =>
      'Verlassen fehlgeschlagen. Versuch es erneut.';

  @override
  String get chatInfoCreatorLeaveTitle => 'Du bist Gründer';

  @override
  String get chatInfoCreatorLeaveMessage =>
      'Übergib die Gruppe zuerst an ein Mitglied: Tippe in der Liste auf die Person und wähle „Gruppe übergeben“. Danach kannst du sie verlassen.';

  @override
  String get chatInfoCreatorLeaveAloneMessage =>
      'Du bist das einzige Mitglied, deshalb kannst du die Gruppe an niemanden übergeben. Du kannst sie stattdessen löschen – das lässt sich nicht rückgängig machen.';

  @override
  String get chatInfoDeleteGroup => 'Gruppe löschen';

  @override
  String chatInfoDeleteTitle(String name) {
    return '$name löschen?';
  }

  @override
  String get chatInfoDeleteMessage =>
      'Die Gruppe wird für alle Mitglieder gelöscht, samt Verlauf. Das lässt sich nicht rückgängig machen.';

  @override
  String get chatInfoDeleteConfirm => 'Löschen';

  @override
  String get chatInfoGroupDeleted => 'Gruppe gelöscht.';

  @override
  String get chatInfoGotIt => 'Verstanden';

  @override
  String get chatInfoCodeCopied => 'Code kopiert!';

  @override
  String get chatGroupJoinedHint =>
      'Gruppe beigetreten! Du findest sie in deiner Chatliste.';

  @override
  String get createPostImageProcessFailed =>
      'Bild konnte nicht verarbeitet werden';

  @override
  String get createPostImageUploadFailed => 'Bild-Upload fehlgeschlagen';

  @override
  String get createPostFailed => 'Post konnte nicht erstellt werden';

  @override
  String get createPostSomethingWrong => 'Etwas ist schiefgelaufen';

  @override
  String messengerRequestsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen möchten dir schreiben',
      one: '1 Person möchte dir schreiben',
    );
    return '$_temp0';
  }

  @override
  String rankingStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String rankingRatingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count RATINGS',
      one: '1 RATING',
    );
    return '$_temp0';
  }

  @override
  String rankingPointsToNext(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Punkte bis zum nächsten Platz',
      one: 'Noch 1 Punkt bis zum nächsten Platz',
    );
    return '$_temp0';
  }

  @override
  String get timeJustNow => 'gerade eben';

  @override
  String timeMinutesAgo(int count) {
    return 'vor $count Min.';
  }

  @override
  String timeHoursAgo(int count) {
    return 'vor $count Std.';
  }

  @override
  String timeDaysAgo(int count) {
    return 'vor $count Tg.';
  }

  @override
  String get timeToday => 'Heute';

  @override
  String get timeYesterday => 'Gestern';

  @override
  String get verifyTitle => 'E-Mail bestätigen';

  @override
  String verifySubtitle(String email) {
    return 'Wir haben dir einen 6-stelligen Code an $email geschickt.';
  }

  @override
  String get verifyButton => 'Bestätigen';

  @override
  String get verifyResend => 'Code erneut senden';

  @override
  String verifyResendIn(int seconds) {
    return 'Neuer Code in $seconds s';
  }

  @override
  String get verifyResent => 'Neuer Code ist unterwegs.';

  @override
  String get verifySpamHint =>
      'Nichts angekommen? Schau auch im Spam-Ordner nach.';

  @override
  String get verifyCodeInvalid =>
      'Code falsch oder abgelaufen. Fordere bei Bedarf einen neuen an.';

  @override
  String get verifyTooManyRequests =>
      'Zu viele Versuche. Warte kurz und versuch es dann nochmal.';

  @override
  String get verifyCooldown =>
      'Bitte warte kurz, bevor du einen neuen Code anforderst.';

  @override
  String get verifyError =>
      'Etwas ist schiefgelaufen. Bitte versuche es nochmal.';

  @override
  String get resetEmailInvalid => 'Bitte gib eine gültige E-Mail-Adresse ein.';

  @override
  String get resetPasswordLength =>
      'Dein neues Passwort braucht 8 bis 128 Zeichen.';

  @override
  String get resetDailyLimit =>
      'Zu viele Fehlversuche heute. Bitte versuche es morgen erneut.';

  @override
  String get resetTitle => 'Passwort vergessen?';

  @override
  String get resetEmailSubtitle =>
      'Gib deine E-Mail-Adresse ein. Wir schicken dir einen Code, mit dem du ein neues Passwort festlegst.';

  @override
  String get resetSendButton => 'Code senden';

  @override
  String get resetCodeTitle => 'Neues Passwort';

  @override
  String resetCodeSubtitle(String email) {
    return 'Gib den Code ein, den wir an $email geschickt haben, und wähle ein neues Passwort.';
  }

  @override
  String get resetNewPasswordHint => 'Neues Passwort (mind. 8 Zeichen)';

  @override
  String get resetButton => 'Passwort ändern';

  @override
  String get profileRankingTitle => 'VOTING';

  @override
  String get profileRankingEmptyOwn =>
      'Stell beim Posten einen Post ins Voting – deine Follower können ihn dann 7 Tage lang bewerten.';

  @override
  String get profileRankingEmptyForeign => 'Noch keine Posts im Voting.';

  @override
  String get profileRankingError => 'Voting konnte nicht geladen werden.';

  @override
  String get profileRankingRetry => 'Erneut versuchen';

  @override
  String get profileRankingActive => 'läuft noch';

  @override
  String get profileRankingEnded => 'beendet';

  @override
  String get profileRankingPhotoPost => 'Foto';

  @override
  String get profileRankingShowMore => 'Mehr anzeigen';

  @override
  String profileRankingRateCardTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Posts warten auf deine Bewertung',
      one: '1 Post wartet auf deine Bewertung',
    );
    return '$_temp0';
  }

  @override
  String get profileRankingHoldHint => 'Zum Bewerten gedrückt halten';

  @override
  String get profileRankingRateButton => 'Bewerten';

  @override
  String get profileRateHintLike => 'Doppeltipp = Gefällt mir';

  @override
  String get profileRateHintSkip => 'Wegwerfen = Weiter';

  @override
  String get profileRateDoneTitle => 'Alles bewertet!';

  @override
  String get profileRateDoneMessage =>
      'Danke! Wie die Posts abschneiden, siehst du im Profil.';

  @override
  String get profileRateDoneButton => 'Fertig';

  @override
  String get profileRateActionLike => 'Gefällt mir';

  @override
  String get profileRateActionSkip => 'Weiter';

  @override
  String get profileRateFailed =>
      'Bewertung nicht gesendet – der Post kommt am Ende nochmal.';

  @override
  String get createPostRankingTitle => 'Ins Voting stellen';

  @override
  String get createPostRankingInfo =>
      '7 Tage von deinen Followern bewertet · 1 Post pro Tag';

  @override
  String createPostRankingTaken(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Heute schon vergeben · wieder frei in $hours Std.',
      one: 'Heute schon vergeben · wieder frei in 1 Std.',
    );
    return '$_temp0';
  }

  @override
  String get createPostRankingOk => 'Dein Post ist jetzt im Voting 🎉';

  @override
  String get createPostRankingSlotTaken =>
      'Post ist online – heute ist aber schon ein Post im Voting.';

  @override
  String get createPostRankingFailed =>
      'Post ist online – ins Voting stellen hat nicht geklappt.';

  @override
  String get rankingRevealTap => 'Tippen zum Aufdecken';

  @override
  String get rankingRevealToday => 'Heute bewertest du';

  @override
  String rankingRevealPosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Posts',
      one: '1 Post',
    );
    return '$_temp0';
  }

  @override
  String get editProfileImageProcessFailed =>
      'Bild konnte nicht verarbeitet werden';

  @override
  String get editProfileImageUploadFailed =>
      'Bild-Upload fehlgeschlagen. Versuch es erneut.';

  @override
  String get editProfileSaveFailed =>
      'Profil konnte nicht gespeichert werden. Versuch es erneut.';

  @override
  String get editProfileTitle => 'Profil bearbeiten';

  @override
  String get editProfilePhotoHint => 'Tippen, um dein Bild zu ändern';

  @override
  String get editProfileBioLabel => 'DEINE STORY';

  @override
  String get editProfileVibesLabel => 'DEINE VIBES';

  @override
  String get editProfileSave => 'Speichern';

  @override
  String get editProfileDiscardTitle => 'Änderungen verwerfen?';

  @override
  String get editProfileDiscardMessage =>
      'Deine Änderungen am Profil werden nicht gespeichert.';

  @override
  String get editProfileDiscardConfirm => 'Verwerfen';

  @override
  String editProfileVibesHint(int max) {
    return 'Wähle bis zu $max';
  }

  @override
  String get offlineStartTitle => 'Keine Verbindung';

  @override
  String get offlineStartMessage =>
      'Wir erreichen den Server gerade nicht. Deine Chats und ungesendeten Nachrichten bleiben auf deinem Gerät.';

  @override
  String get offlineStartRetryButton => 'ERNEUT VERSUCHEN';

  @override
  String get chatMessagePending => 'Wird gesendet';

  @override
  String get chatMessageFailedTitle => 'Nicht gesendet';

  @override
  String get chatMessageFailedBody =>
      'Diese Nachricht konnte nicht zugestellt werden.';

  @override
  String get chatMessageRetry => 'Erneut senden';

  @override
  String get chatMessageRetrySubtitle =>
      'Kommt beim Empfänger höchstens einmal an';

  @override
  String get chatMessageDelete => 'Löschen';

  @override
  String get chatMessageDeleteSubtitle => 'Entfernt sie aus diesem Chat';
}
