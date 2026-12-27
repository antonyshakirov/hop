import Foundation
import HopCore

enum AppLanguage: String, CaseIterable, Identifiable {
    case en, ru, de, es, pt, fr, it, zh, ja, nl, ko, th, vi, hi, id, tr, pl
    case sr, ar, he, fa, ur

    var id: String { rawValue }

    /// Languages written right to left. Hop picks its language in-app rather
    /// than through the system locale, so nothing else can tell SwiftUI which
    /// way a window should run – see `hopLayoutDirection()`.
    var isRTL: Bool {
        switch self {
        case .ar, .he, .fa, .ur: return true
        default: return false
        }
    }

    var nativeName: String {
        switch self {
        case .en: return "English"
        case .ru: return "Русский"
        case .de: return "Deutsch"
        case .es: return "Español"
        case .pt: return "Português"
        case .fr: return "Français"
        case .it: return "Italiano"
        case .zh: return "中文"
        case .ja: return "日本語"
        case .nl: return "Nederlands"
        case .ko: return "한국어"
        case .th: return "ไทย"
        case .vi: return "Tiếng Việt"
        case .hi: return "हिन्दी"
        case .id: return "Bahasa Indonesia"
        case .tr: return "Türkçe"
        case .pl: return "Polski"
        case .sr: return "Српски"
        case .ar: return "العربية"
        case .he: return "עברית"
        case .fa: return "فارسی"
        case .ur: return "اردو"
        }
    }

    /// English name – used only for alphabetical ordering in lists.
    var englishName: String {
        switch self {
        case .en: return "English"
        case .ru: return "Russian"
        case .de: return "German"
        case .es: return "Spanish"
        case .pt: return "Portuguese"
        case .fr: return "French"
        case .it: return "Italian"
        case .zh: return "Chinese"
        case .ja: return "Japanese"
        case .nl: return "Dutch"
        case .ko: return "Korean"
        case .th: return "Thai"
        case .vi: return "Vietnamese"
        case .hi: return "Hindi"
        case .id: return "Indonesian"
        case .tr: return "Turkish"
        case .pl: return "Polish"
        case .sr: return "Serbian"
        case .ar: return "Arabic"
        case .he: return "Hebrew"
        case .fa: return "Persian"
        case .ur: return "Urdu"
        }
    }

    /// Order for language pickers – standard, matching system lists:
    /// alphabet of NATIVE names (Deutsch, English, Español… then Russian and 中文 by their native names).
    static var pickerOrder: [AppLanguage] {
        allCases.sorted { $0.nativeName.localizedCompare($1.nativeName) == .orderedAscending }
    }

    /// The system language if we support it; English otherwise.
    static var system: AppLanguage {
        for preferred in Locale.preferredLanguages {
            let code = String(preferred.prefix(2))
            if let lang = AppLanguage(rawValue: code) { return lang }
        }
        return .en
    }
}

enum L10nKey: String, CaseIterable {
    case barAppMixerState, barCallMixerState, barRunning, barStopped
    case barMemoryTooltip
    case barTitle, barRotating, barTogether, barDetailed, barHint, barDiskFree, barSwap, barCycles, barAdapter
    case tabTimer, tabSystem, tabEmptyHint, tabChangeIcon, tabDelete, tabNew, tabMaxHint, moduleMoveTo, back, settingsTitle, systemSettingsTitle
    case dragToSet, awakeOff, minUnit
    case menuBarCountdown, launchAtLogin, onFinish, language, languageAuto
    case soundBanner, soundOnly, silent
    case memPressureNote, thermalNote
    case thLoad, thGpu, thDisk, thBatt, thBattNote, colYellow, colRed, resetDefaults
    case notifTitle, notifBody
    case notifTorrentDownloadedSeeding, notifTorrentDownloaded
    case notifTorrentSeedingFinished
    case aboutTitle, aboutTimer, aboutAwake, aboutSystem, aboutFooter, aboutProductPage, aboutSupport
    case aboutHowTitle, aboutHowBody
    case news25Cooling, news25Lid, news25Clipboard, news26Plugins, featurePrompterTitle, featurePrompterBody, featureTry, news26Steady, news26Fixes
    case prompterLabel, purposePrompter, docPrompterFull
    case hardwareUpdateService, hardwareUpdateNeeded, hardwareUpdateWaiting
    case coolingCurrent, coolingRange, coolingTarget, coolingRPM, coolingRPMHint, coolingApplying, coolingFanless, coolingReadFailed, coolingFrom, coolingFullAt, coolingInvalidCurve, hardwareCopyDiagnostics, coolingRetry
    case coolingTitle, coolingFan, coolingAutomaticHint, coolingAutomatic, coolingMaximum, coolingFixed, coolingCurve, coolingApply, coolingCurveHint, hardwareInstall, hardwareRemove, hardwareApprove, hardwareInstallHint, hardwareApprovalHint, hardwarePending, hardwareBattery, hardwareThermal, hardwareExpired, hardwareHeartbeat, hardwareSensor, hardwareUnsupported, hardwareBusy, hardwareFailure, hardwareSignedRequired, hardwareConnection, hardwareReconnect, coolingExternal
    case tabClipboard, clipboardEmpty, clipboardClear, clipboardCopied, clipboardNoResults
    case clipboardLimit, tabOrderLabel, aboutClipboard
    case clipVisibleRows
    case awakeKeepDisplay, awakeLid, awakeLidNote, awakeLidEnabling, awakeLidDisabling
    case timerStyle, styleCompact, styleLarge
    case menuOpen, menuQuit
    case unitKbps, menuStopTimer, menuStopStopwatch, menuDisableAwake
    case convClearDone, convAutoClearLabel, speedResponsiveness
    case speedtestRowLabel
    case uninstallAccessNote, uninstallRemovedApps, uninstallGoneBadge
    case torrentPause, torrentResume, clipRowHint
    case speedtestLabel, speedtestRun, speedtestFail, unitMbps, showSpeedtestLabel
    case speedtestStop
    case themeAuto, appIconLabel, searchLabel
    case quitConfirmTitle, quitConfirmBody, quitConfirm, quitCancel, okLabel
    case fieldCommit
    case axisNow
    case clipboardLimitNote
    case settingsClipToFile, settingsClipToFileAsk, clipSaveToFile
    case settingsClipToFileFormat, settingsClipToFileNote
    case tipCopy, tipPasteInto, tipExpand, tipCollapse, tipClearSearch, tipHasNote, tipStartTask, tipStopTask, tipOpenFolder, tipCollapseList, tipExpandList
    case tipCommitRun
    case tipPreset, tipAdjustTime, tipCycleTemplate, tipPlayPause, tipResetTimer, tipRestoreTime, tipAwakeFor, tipLockFor, tipRunSpeedtest, tipOpenVpnApp, tipSnapLeftHalf, tipSnapRightHalf, tipSnapTopHalf, tipSnapBottomHalf, tipSnapTopLeft, tipSnapTopRight, tipSnapBottomLeft, tipSnapBottomRight, tipSnapCenter, tipSnapMaximize
    case tipSnapLeftThird, tipSnapCenterThird, tipSnapRightThird, tipSnapLeftTwoThirds, tipSnapRightTwoThirds, tipSnapCenterHalf, tipSnapTopThird, tipSnapBottomThird
    case appsRemoveApp, tipOpenArchives, tipBrowseConvert, tipBrowseArchive, tipBrowseImage
    case uninstallRemoveLeftovers, uninstallHeavySection, uninstallSelectAll, uninstallScanning, uninstallBack, uninstallSortName, uninstallSortSize, uninstallPartApp, uninstallPartData
    case tipPresetSet, tipLockForever, tipAwakeForever
    case tipPlayStart, tipPlayResume, tipPlayPauseNow, tipResetTo, tipAddMinutes, tipTakeMinutes, tipRestoreTo, tipDigits, tipClipClear, vpnSwitchOn, vpnSwitchOff
    case uninstallModeClean, uninstallLeftovers, uninstallTrashSection, uninstallEmptyTrash
    case uninstallAllCaches, uninstallPickApp, uninstallRescan, uninstallCacheWord
    case uninstallNeedsFullDisk, uninstallOpenFullDisk
    case uninstallModeApp, uninstallModeCache, uninstallModeInstallers, uninstallCacheNote, uninstallMixedNote, uninstallInstallersNote, uninstallClearCache, uninstallRemoveInstallers, uninstallNoInstallers
    case toolsShortConvert, toolsShortArchive, toolsShortUninstall, settingsToolsOneRow
    case uninstallLabel, uninstallDrop, uninstallPick, uninstallAnother, uninstallNothingFound, uninstallShared, uninstallByName, uninstallNeedsAdmin, uninstallRemove, uninstallRemoveAdmin, uninstallTrashNote, uninstallCantQuit, uninstallDone, uninstallFailed, uninstallStayed, uninstallLeftReceipts, uninstallLeftSpotlight, uninstallLeftLogs, uninstallLeftKeychain, uninstallLeftExtension
    case legendLoad, legendTemp, legendNow, legendMemShare, legendDown, legendUp, monitorWindowLabel, redAlertLabel, redAlertBatteryLabel
    case windowsLayoutLabel, windowsHotkeysLabel
    case windowsGrid, windowsRow
    case convCanImages, convCanVideo, convCanAudio, convCompressOnly, convUnsupported, convConvert, convConverting, convApproxNote, convClear, convQualityOriginal, windowsLabel, showWindowsLabel, modulesLabel, monitorColorLabel
    case convertLabel, showConvertLabel, convDrop, convFormatLabel, convScaleLabel, convQualityLabel, convDestLabel, convDestDownloads, convDestSame
    case hotkeysLabel, hkPanel, hkTimer, hkAwake, hkRecord, hkTaken, hkDisable
    case guideLink, groupAppearance
    case purposeTimer, purposeAwake, purposeClipboard, purposeConvert, purposeWindows, purposeSpeedtest, purposeTorrent, purposeColor, purposeOcr, purposeShot, purposeAnnotate, purposeArchive, purposeKeyboard, purposeVpn, purposeUninstall, purposeSystem, purposeTracker, purposeTodos
    case monitorDetailedLabel, thGeneralNote
    case showTimerLabel, showAwakeLabel, showClipboardLabel, showTorrentLabel
    case displayStyleLabel, styleDots, styleText, styleUnits, unitSec, digitsSizeLabel, digitsLargeLabel, digitsSmallLabel
    case updateAvailable, updateNow, updateLater
    case safeModeTitle, safeModeHint
    case convAudioOnlyHint, convFileFailed, convSqueezeHint, convCompressLabel, convResolutionLabel
    case convFrameLabel, convFitLabel, convFitCrop, convFitBars, convFitBlur
    case convPresetLabel, convPresetHint
    case convRepackNote, convRepackFetching, convRepackFailed
    case convIWorkNote
    case convReveal
    case pauseMediaLabel, pauseMediaHint
    case convCantLine
    case stopwatchLabel, showPresetsLabel, showCyclesLabel
    case awakeKeepDisplayNote
    case cyclesLabel, workLabel, restLabel, cycleTemplatesLabel
    case themeLabel, themeDark, themeLight, onboardStart
    case soundsLabel, volumeLabel, muteAllLabel, muteAllNote, awakeCuesLabel, scrubTicksLabel, alarmStopLabel
    case resetThresholds
    case aboutTabGeneral, aboutTabTimer, aboutTabMore
    case presetsLabel, updatesLabel, autoUpdateLabel, checkUpdates, upToDate, updDownloading, updInstalling, updFailed, updDeferred, versionLabel
    case statMemory, statNetwork, statDisk, statBattery, statHealth, statPower, statReboot, statFree, diskSpaceLabel, agoFormat, statCycles, statCharging, statAdapter, statCharge, statDraw, unitGB, unitMBs, unitKBs, unitBs, unitW, unitDay, unitHour, unitMin, tempUnitLabel
    case aboutTabNews, docNews, newsAllReleases
    case torrentLabel, torrentEnable, torrentGetting, torrentVerifying
    case torrentDrop, torrentPaste
    case torrentPeers, torrentEta, torrentRatio, torrentReveal
    case torrentRemoveConfirm, torrentRemoveKeep, torrentRemoveDelete, torrentRemoveTorrent
    case torrentFilesRemoved
    case torrentFolderLabel, torrentStopRatio, torrentRateLabel, torrentAdvancedInfo, torrentRateHint
    case torrentAll, torrentNone, torrentFilesSummary, torrentFetching, torrentNeedsFree, torrentDownload
    case torrentMakeDefault, torrentReadFailed
    case torrentAdd, torrentRemove, torrentShowWhenEmpty
    case torrentAddHint, torrentDefaultAsk, torrentDefaultDo, torrentDefaultLater
    case featureNewBadge, featureEnable, featureHide, featureTorrentTitle, featureTorrentBody
    case torrentEngineNote
    case featureShowHere, featureSave
    case trackerLabel, trackerNewTask, trackerDelete, trackerEditHint, trackerBarTime, trackerLongRun
    case trackerNewProject, trackerPeriodToday, trackerPeriodWeek, trackerPeriodTotal
    case trackerHistory, trackerHistoryAdd, trackerAdjustment, trackerYesterday
    case trackerExportLabel, trackerExportButton, trackerExportFormat
    case trackerOverrunBanner, trackerOverrunDismiss
    case settingsTabLayout
    case tabDeleteConfirm, modulesTableHint, catalogAgentNote, catalogTrayTitle, streakHint, streakNow, streakBest
    case todosLabel, todosNew
    case vpnLabel, vpnEmpty, vpnOpenApp
    case appsLabel, appsEmpty, appsEditingHint, appsDone, appsAddShelf
    case appsAddApp, appsEditGrid, appsNamePlaceholder, appsShowNames, appsRemoveShelf
    case appsPerRow
    case appsDeleteConfirm
    case todoNotePlaceholder, todoRemindLabel, todoRepeatLabel
    case todoRemindToday, todoRemindTomorrow, todoRemindPickDate
    case todoRemindClear, todoImportantLabel, todoDoneLabel, todoDeleteHint
    case remindSnooze, remindDone
    case settingsRemindBanner, settingsRemindSound, settingsRemindMark
    case soundMenuBarMark
    case settingsVpnMark, settingsVpnHoldOff, settingsVpnHoldOffNote
    case settingsOcrWindow, ocrPreparing, ocrPreparingDetail
    case aboutSocial
    case settingsGroupTime, settingsGroupFiles, settingsGroupScreen, settingsGroupSystem, news245Bar, news245Groups, news245Action, news245Panel
    case news24Mixer, news24AI, news24Icon, news24Torrents, news24Windows
    case news23Leftovers, news23Mac, news23Clipboard, news23More
    case news22Network, news22Mac27, news22More, newsEnableNetwork, newsDisableNetwork, newsNotNow
    case networkFollowShort, networkRemoveRule
    case networkStopped
    case menuCloseWindows, networkFilterSwitch, networkFilterHelp, networkOffAllowsAll, torrentRemoveHelp, torrentRemoveDeleteHelp, torrentRemoveKeepHelp, torrentFileRemoveHelp, torrentFileDeleteHelp, torrentFileKeepHelp, hkShotWindow, hkShotScreen, hkShotRepeat, hkAnnotatePass
    case settingsNetworkAsk, settingsNetworkAskNote, networkAskWholeProgram, networkAskMore
    case networkAllowed, networkBlocked, networkSectionSeen, networkSectionAny, networkSectionOthers, networkSetupTitle, networkStepOpen, networkStepPath, networkStepAllow, networkImport, networkExport, networkSortTitle, networkSortAppearance, networkSortName, networkSortRecent, networkImported, networkImportEmpty, networkAddTitle, networkRuleWhat, networkAddressHint, networkAnyProgram
    case soundSystemDefault, soundListen, soundStopPlayback, soundSampleHint, soundDefaultHint
    case soundCallMix, soundCallStart, soundCallStop
    case soundCallHint, soundCallFailed
    case soundEnabled, soundDisabled, soundCallCloseHint
    case soundOtherSources, soundHiddenSources, soundSourcePin, soundSourceUnpin, soundSourceHide, soundSourceRestore, soundVirtualDevice
    case soundMicrophone, soundInputIncluded, soundMixerBackground, soundMixerPermission
    case soundMacVolume, soundAppVolumeHint
    case soundAddApplication, soundResetApplications
    case soundQuickMixOn, soundQuickMixOff, soundQuickMixStarting
    case soundAppPlaying, soundAppIdle, soundAppNotRunning, soundAppWaiting, soundAppRouteFailed, soundAppPin, soundAppUnpin, soundAppMoveUp, soundAppMoveDown
    case soundMixerStart, soundMixerStop, soundMixerStarting, soundMixerApps, soundMixerInputs, soundMixerGain, soundMixerBass, soundMixerEmpty, soundMixerVirtualHint, soundMixerHint, soundMixerRequirement
    case onbSoundTitle, onbSoundBody
    case soundLabel, soundOutput, soundInput, soundOpen, soundMute, soundUnmute, soundVolume, soundNoDevice, soundVolumeUnavailable, soundMuteUnavailable, soundCheckMic, soundStopMic, soundLevel, soundPermission, soundFailed, soundCurrentMicOnly, soundMuted, soundMicMuteKey, soundInputChanged, purposeSound, docSoundFull
    case networkLabel, purposeNetwork, networkOpenWindow, networkSwitchOn, networkFilterIsOff, networkInstalling, networkNeedsApproval, networkFailed, networkRulesCount, networkOpenSettings, networkSearch, networkFilterAll, networkFilterBlocked, networkFilterRecent, networkAddRule, networkChooseApp, networkRuleProgram, networkRuleAddress, networkBlock, networkAllow, networkAdd, networkEmpty, networkNothingFound, networkAllowProgram, networkBlockProgram, networkAddressesCount, networkFollowProgram, networkBlockAddress, networkAllowAddress, docNetworkFull
    case settingsImportantOnTop, settingsArchiveCompleted
        case settingsFirstWeekday, settingsAuto
    case visibleRowsLabel
    case donateTitle, donateBody, donateAction
    case menuShareHop, shareTitle, shareBody, shareButton, shareCopyLink, shareCopied, shareStar, shareMessage
    case torrentRemoveSource, torrentRemoveAll, torrentSourceUnavailable, torrentSourceDeleteFailed
    case torrentShortList, torrentShortSource, torrentShortAll
    case menuBarIconOnly
    case coloredIndicators, coloredIndicatorsNote
    case colorLabel, colorPick, colorPicking, colorEmpty, hkColor
    case ocrLabel, ocrRead, ocrHint, ocrSelecting, ocrReading, ocrCopied
    case ocrNothing, ocrNeedsPermission, ocrOpenSettings, ocrFailed
    case archiveLabel, archiveDrop, archiveDropHint, archiveUnpacking, archivePacking
    case archiveUnpacked, archivePacked, archiveGettingHelper, archiveHelperFailed
    case archiveEmpty, archiveFailed
    case convCanDocuments, convModeLabel, convModeCompress, convDocNote
    case convCanPages, convCanLink, convPageRenderNote, convPageTextNote
    case keylockLabel, keylockStart, keylockStop, keylockSecondsUnit, keylockTitle
    case ocrPaste, ocrWindowDrop, ocrWindowEmpty, ocrWindowInHistory, copyLabel
    case ocrOpenLink
    case shotLabel, shotArea, shotWindow, shotScreen, shotRepeat, shotHintWindow, shotHintRepeat, shotHintCancel, shotFolderLabel, shotFormatLabel, shotDelayLabel, shotDelayOff, shotPointerLabel, shotOneWindow, shotSharedColour, shotCloseTitle, shotCloseBody, shotCloseConfirm, annotateLabel, annotateStart, annotateDrawMode, holdDrawLabel, holdDrawColour, annotateClickMode, annotateClear, annotateExit, mkSelect, mkPencil, mkFading, mkMarker, mkArrow, mkLine, mkRect, mkOval, mkSteps, mkText, mkMagnifier, mkBlur, mkEraser, mkCrop, mkUndo, mkRedo, mkWidth, mkDoSelect, mkDoPencil, mkDoFading, mkDoMarker, mkDoArrow, mkDoLine, mkDoRect, mkDoOval, mkDoSteps, mkDoText, mkDoMagnifier, mkDoBlur, mkDoEraser, mkDoCrop, mkPressAgain, mkSaved, mkSaveFailed, mkCopyFailed, mkFold, mkUnfold, mkDoUndo, mkDoRedo, mkDoClear, mkDoSave, mkDoCopy, mkDoWidth, mkDoColour, mkDoCursor, mkDoDraw, blurInside, blurAround, blurStrength, blurDim, blurPixels, shapeLasso, dressLabel, dressBackground, dressPadding, dressCorners, dressShadow, dressBrowser, dressAddress, dressOwn, dressOwnGradient, markLabel, markText, markImage, markOpacity, markSize, markSpot, markTiled, markSpread, markSlant, spotTopLeft, spotTopRight, spotBottomLeft, spotBottomRight, spotCentre
    case colorLimit
    case thSwap
    case windowsInDock, windowsInDockNote
    case featureArchiveFormats, featureAppsDetail
    case featureUninstallDetail
    case archiveMakeDefault, archiveRestoreSystemHandlers
    case archiveDestDesktop, archiveRunExtract, archiveRunPack, archiveDenied
    case archivePasteHint, archiveQueueClear
    case keylockBody, keylockDone, keylockChord, supportBotWord
    case defaultHandlerDone
    case permPledgeTitle, permPledgeBody, permPledgeLink, moduleEnable
    case moduleDisable, moduleTurnOff
    case automationAgentModelNote, automationAgentPickerLabel, automationAgentOther, automationAgentRunTerminal
    case automationAgentCheck, automationAgentFileNote, automationAgentMenuNote, automationAgentOtherNote
    case moduleOffCountdown, moduleOffAwake, moduleOffTracker
    case moduleOffTorrent, moduleOffJob, moduleOffReminders
    case onbWelcomeBody, onbFreeBody, onbGroupHint, onbPermBody, setupReplayLabel, setupReplayButton, setupReplayNote, automationTab, automationCopy, automationCopied, automationReveal, automationBridgeTitle, automationBridgeNote, automationHopctlTitle, automationHopctlNote, automationHopctlLinkNote, automationHopctlPathNote, automationMcpTitle, automationMcpNote, automationLinksTitle, automationLinksNote, guideSearchPlaceholder, guideSearchEmpty, settingsSearchPlaceholder, settingsSearchEmpty, paletteTitle, palettePlaceholder, paletteEmpty
    case onbGroupTime, onbGroupFiles, onbGroupScreen, onbGroupMarkup, onbGroupSoundCamera, onbGroupMac, onbGroupNetwork, onbGroupDesk
    case onbDoneTitle, onbDoneBody, onbNext, onbBack, onbSkip, onbSummaryTitle, onbSummarySubtitle, purposeApps, onbLayoutTitle, onbLayoutBody
    case onbHotkeysBody, hotkeysMasterLabel, hotkeysMasterBody, onbHotkeysZonesBody, onbHotkeysScreenTitle, onbHotkeysScreenBody
    case onbPrivacyTitle
    case onbWelcomeSetup, onbSetupTitle
    case onbSampleTaskA, onbSampleTaskB
    case onbSampleTrackA, onbSampleTrackB, onbSampleOcr
    case onbPrivacyNoServer, onbPrivacyNoAnalytics, onbPrivacyOpenSource
    case featureModulesTitle, featureModulesBody, featureModulesConverter
    case news19Tracker, news19Presets, news19Remux, news19IWork, news19Vpn, newsMore, newsGotIt
    case news191Signed, news191Permissions
    case news110Permissions, news110Settings, news110Lock
    case news20Lighter, news20Adds, news20Ahead
    case news21Shot, news21Draw, news21More, news211Hold
    case permTab, permGranted, permNotGranted, permWhenUsed, permGrant
    case permRestartTitle, permRestartBody, permRestart, permRevoke
    case docGeneral, docTimerFull, docAwakeFull, docClipboardFull
    case docConverterFull, docConverterDocs, docWindowsFull, docSpeedFull
    case docTorrentFull, docColorFull, docOcrFull, docShotFull, docAnnotateFull, docArchiveFull
    case docKeylockFull, docVpnFull, docUninstallFull
    case docMonitorRows, docMonitorRows2, docMonitorColors
    case docTrackerFull, docTodosFull, docAppsFull
    case guideTab
    case moduleHowTitle
    case permNetworkTitle, permNetworkBody
    case permAccessibilityTitle, permAccessibilityBody
    case permScreenTitle, permScreenBody, permNotifyTitle, permNotifyBody
    case permAdminTitle, permAdminBody, permLoginTitle, permLoginBody
    case permNeverTitle, permNeverBody
    /// The three states of the one switch the lock, the zones and the paste
    /// share, plus the lock admitting macOS took its tap away.
    case permNoAccess, keylockBroken
}

enum L10n {
    /// "auto" in UserDefaults = follow the system language.
    static var current: AppLanguage {
        resolve(UserDefaults.standard.string(forKey: SettingsKey.appLanguage))
    }

    static func resolve(_ raw: String?) -> AppLanguage {
        guard let raw, let lang = AppLanguage(rawValue: raw) else { return .system }
        return lang
    }

    /// Translation completeness diagnostics (dev mode --l10n-check).
    static func missingKeys() -> [String] {
        var out: [String] = []
        for lang in AppLanguage.allCases {
            for key in L10nKey.allCases where table(lang)[key] == nil {
                out.append("\(lang.rawValue).\(key.rawValue)")
            }
        }
        return out
    }

    /// The words a language does not let a line end on: its one-letter words
    /// and, where the language holds to the fuller convention, its short
    /// prepositions, conjunctions and particles. An empty set means the language
    /// has no such convention — German, Turkish and Indonesian write their short
    /// words onto the word they belong to, Chinese, Japanese, Korean and Thai do
    /// not wrap on spaces, Hebrew attaches its conjunction to the word itself,
    /// Hindi puts its short words after the noun rather than in front of it, so
    /// nothing stands at the end of a line waiting for the next word, and Dutch
    /// simply does not hold to the rule.
    /// SPEC: docs/spec.md — "Localization".
    static func shortWords(_ lang: AppLanguage) -> Set<String> {
        switch lang {
        case .ru:
            return ["в", "к", "с", "о", "у", "я", "а", "и",
                    "на", "за", "по", "до", "из", "от", "об", "со", "во", "ко",
                    "не", "ни", "но", "да", "то",
                    "для", "или", "над", "под", "при", "без", "про", "что",
                    "как", "чем", "изо", "обо", "ото"]
        case .sr:
            return ["у", "о", "с", "к", "а", "и",
                    "ка", "са", "из", "на", "за", "до", "по", "од", "уз",
                    "не", "ни", "да",
                    "или", "али", "код", "пре", "уза", "под", "над", "при", "без"]
        case .en: return ["a", "i"]
        case .es: return ["a", "y", "o", "e", "u"]
        case .pt: return ["a", "e", "o", "à"]
        case .it: return ["e", "a", "o", "i", "è"]
        case .fr: return ["à", "a", "y"]
        case .vi: return ["ở"]
        case .pl: return ["w", "z", "i", "o", "a", "u"]
        case .fa, .ar: return ["و"]
        case .ur: return ["اور", "و"]
        case .de, .zh, .ja, .nl, .ko, .th, .hi, .id, .tr, .he: return []
        }
    }

    /// Particles that lean on the word before them: a line may not start with
    /// one, so they are joined backwards rather than forwards.
    /// SPEC: docs/spec.md — "Localization".
    static func trailingWords(_ lang: AppLanguage) -> Set<String> {
        switch lang {
        case .ru: return ["же", "ли", "бы", "б"]
        case .sr: return ["ли", "би"]
        case .th: return ["ๆ"]
        case .en, .de, .es, .pt, .fr, .it, .zh, .ja, .nl, .ko, .vi,
             .hi, .id, .tr, .pl, .ar, .he, .fa, .ur: return []
        }
    }

    /// Keys whose text carries an invisible character the tables do not allow or
    /// that has nothing to do there, each with the character and where it stands,
    /// since nothing in the entry itself shows it. The gate reads the table
    /// rather than the source, so an escape and a raw character are weighed the
    /// same (dev mode --l10n-check). SPEC: docs/spec.md — "Localization".
    static func strayMarks() -> [String] {
        var out: [String] = []
        for lang in AppLanguage.allCases {
            for key in L10nKey.allCases {
                guard let text = table(lang)[key],
                      let mark = InvisibleMarks.strayMark(text, rightToLeft: lang.isRTL)
                else { continue }
                out.append(String(format: "%@.%@ — U+%04X at %d",
                                  lang.rawValue, key.rawValue, mark.scalar.value, mark.offset))
            }
        }
        return out
    }

    /// Keys in a right-to-left language whose text holds a line that reads back
    /// to front, with the line itself, since a line takes its direction from its
    /// first strong letter rather than from the interface. A leading direction
    /// mark is what turns such a line round (dev mode --l10n-check).
    /// SPEC: docs/spec.md — "Localization".
    static func backwardsLines() -> [String] {
        var out: [String] = []
        for lang in AppLanguage.allCases where lang.isRTL {
            for key in L10nKey.allCases {
                guard let text = table(lang)[key],
                      let line = InvisibleMarks.openingLeftToRight(text) else { continue }
                out.append("\(lang.rawValue).\(key.rawValue) — \(line.prefix(48))")
            }
        }
        return out
    }

    /// Keys whose translation does not carry the same substitutions as the
    /// English one: a place number the sentence numbers differently, a `%@` a
    /// translator dropped, a brace left open. What is missing prints nothing
    /// where a file name or a figure belongs, and a place number with no value
    /// behind it prints itself, so the gate compares the two sets rather than
    /// waiting for the screen to show it (dev mode --l10n-check).
    /// SPEC: docs/spec.md — "Localization".
    static func mismatchedSubstitutions() -> [String] {
        var out: [String] = []
        for key in L10nKey.allCases {
            guard let english = table(.en)[key] else { continue }
            let wanted = Substitutions.all(english)
            for lang in AppLanguage.allCases where lang != .en {
                guard let text = table(lang)[key] else { continue }
                let has = Substitutions.all(text)
                guard has != wanted else { continue }
                out.append("\(lang.rawValue).\(key.rawValue) — en has "
                           + "\(wanted.joined(separator: " ")), it has \(has.joined(separator: " "))")
            }
        }
        return out
    }

    /// Keys whose text lets a key chord break across two lines. The gate asks
    /// this of the text directly rather than of the rule, so that a join the
    /// rule does not own cannot hide behind the rule agreeing with itself (dev
    /// mode --l10n-check). SPEC: docs/spec.md — "Localization".
    static func brokenChords() -> [String] {
        var out: [String] = []
        for lang in AppLanguage.allCases {
            for key in L10nKey.allCases {
                guard let text = table(lang)[key],
                      HangingWords.chordBreaks(text) else { continue }
                out.append("\(lang.rawValue).\(key.rawValue)")
            }
        }
        return out
    }

    /// Keys whose text still lets a line end on a short word, start on a
    /// particle that leans back, or carries a join the rule would not make, each
    /// with the words around the first place it happens (dev mode
    /// --l10n-check). SPEC: docs/spec.md — "Localization".
    static func hangingWords() -> [String] {
        var out: [String] = []
        for lang in AppLanguage.allCases {
            let words = shortWords(lang)
            let trailing = trailingWords(lang)
            for key in L10nKey.allCases {
                guard let text = table(lang)[key] else { continue }
                let fixed = HangingWords.glued(text, shortWords: words, trailing: trailing)
                guard fixed != text else { continue }
                out.append("\(lang.rawValue).\(key.rawValue) — \(firstDifference(text, fixed))")
            }
        }
        return out
    }

    /// The handful of words around the first character that differs, so the key
    /// says where to look rather than only which entry to reread.
    private static func firstDifference(_ before: String, _ after: String) -> String {
        let a = Array(before), b = Array(after)
        var i = 0
        while i < a.count, i < b.count, a[i] == b[i] { i += 1 }
        let from = max(0, i - 12), to = min(a.count, i + 12)
        let window = String(a[from..<to]).replacingOccurrences(of: "\n", with: " ")
        return (from > 0 ? "…" : "") + window + (to < a.count ? "…" : "")
    }

    /// Substitutes a value into a translated sentence. The value carries its own
    /// direction – a Latin file name, a figure like "5.1 GB", a version number –
    /// so it is wrapped in Unicode isolates. Without them a right-to-left
    /// sentence pulls the neighbouring punctuation to the wrong end of the value
    /// and "5.1 GB given back." reads as ".5.1 GB given back".
    static func fill(_ key: L10nKey, _ lang: AppLanguage, _ value: String) -> String {
        Substitutions.fill(t(key, lang), value)
    }

    /// The same for a sentence that takes more than one value, given in the
    /// order the sentence numbers them: `%1$@`, `%2$@` and so on.
    static func fill(_ key: L10nKey, _ lang: AppLanguage, _ values: [String]) -> String {
        Substitutions.fill(t(key, lang), values)
    }

    /// A value fenced off so the sentence around it keeps its own direction,
    /// in every language.
    static func isolate(_ value: String) -> String {
        Substitutions.isolate(value)
    }

    static func t(_ key: L10nKey, _ lang: AppLanguage) -> String {
        table(lang)[key] ?? table(.en)[key] ?? key.rawValue
    }

    /// Locked: `t()` also runs on background queues (notification callbacks).
    private static func table(_ lang: AppLanguage) -> [L10nKey: String] {
        tableLock.lock(); defer { tableLock.unlock() }
        if let cached = tables[lang] { return cached }
        let merged = jsonTable(lang).merging(overlay(lang)) { _, overlay in overlay }
        tables[lang] = merged
        return merged
    }

    private static let tableLock = NSRecursiveLock()
    private static var tables: [AppLanguage: [L10nKey: String]] = [:]

    /// Unknown keys are dropped: a stale resource in an old bundle must not take the app down.
    private static func jsonTable(_ lang: AppLanguage) -> [L10nKey: String] {
        var table: [L10nKey: String] = [:]
        if let url = localeURL(lang),
           let data = try? Data(contentsOf: url),
           let raw = try? JSONDecoder().decode([String: String].self, from: data) {
            for (name, value) in raw {
                if let key = L10nKey(rawValue: name) { table[key] = value }
            }
        }
        return table
    }

    /// Where one locale's JSON lives: the app bundle's resources in an
    /// installed build, the sources beside this file in a debug build or test
    /// run — resolved from this file's own compile-time path, so `swift test`
    /// and `swift run` need no bundle at all.
    private static func localeURL(_ lang: AppLanguage) -> URL? {
        let name = "\(lang.rawValue).json"
        if let bundled = Bundle.main.resourceURL?
            .appendingPathComponent("locales", isDirectory: true)
            .appendingPathComponent(name),
           FileManager.default.fileExists(atPath: bundled.path) {
            return bundled
        }
        #if DEBUG
        let beside = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .appendingPathComponent("locales", isDirectory: true)
            .appendingPathComponent(name)
        return FileManager.default.fileExists(atPath: beside.path) ? beside : nil
        #else
        // A release build reads only the signed copy inside its own bundle.
        return nil
        #endif
    }

    static func awakeHelp(_ lang: AppLanguage) -> String {
        let text: String
        switch lang {
        case .en: text = "keeps the Mac awake from 15 minutes to ∞. “display stays on” also keeps the screen lit.\n\n{sym:lid} the lid button toggles closed-lid mode independently of Awake. it does not select ∞ or change the timer. amber means active.\n\nwith the lid closed, the mode turns off after the system sleep timeout if no application keeps the Mac awake. macOS then decides when to sleep; manual fans keep their mode.\n\nclosed-lid mode runs through a background service approved once in System Settings. the service restores sleep and fan control on its own: at 10% battery on battery power, when macOS reports overheating, right after Hop quits or crashes, and after 90 seconds if Hop stops responding.\n\nupdates wait until closed-lid mode and manual fan control are off. use the Mac on a firm, ventilated surface."
        case .ru: text = "не даёт маку заснуть от 15 минут до ∞. «экран не гаснет» оставляет включённым и экран.\n\n{sym:lid} кнопка крышки включает и выключает работу с закрытой крышкой независимо от запрета сна. она не выбирает ∞ и не меняет таймер. янтарный цвет означает, что режим активен.\n\nпри закрытой крышке режим выключается после системного срока бездействия, если приложения не удерживают Mac от сна. дальше сон определяет macOS; режим вентиляторов сохраняется.\n\nрежим работает через фоновую службу, которую один раз разрешают в системных настройках. служба сама возвращает сон и управление вентиляторами: при 10% заряда без питания от сети, при сигнале macOS о перегреве, сразу после выхода или сбоя Hop и через 90 секунд, если Hop перестал отвечать.\n\nобновление ждёт выключения режима крышки и ручного охлаждения. ставь Mac на твёрдую поверхность с доступом воздуха."
        case .de: text = "hält den Mac von 15 Minuten bis ∞ wach. „Bildschirm bleibt an“ lässt auch das Display eingeschaltet.\n\n{sym:lid} die Deckeltaste schaltet den Betrieb bei geschlossenem Deckel unabhängig von Awake um. sie wählt weder ∞ noch ändert sie den Timer. Bernstein bedeutet aktiv.\n\nbei geschlossenem Deckel endet der Modus nach dem System-Ruhezustandstimer, wenn keine App den Mac wach hält. danach entscheidet macOS über den Schlaf; der Lüftermodus bleibt bestehen.\n\nder Modus läuft über einen Hintergrunddienst, der einmal in den Systemeinstellungen erlaubt wird. der Dienst stellt Schlaf und Lüftersteuerung selbst wieder her: bei 10% Akku ohne Netzstrom, bei einer Hitzewarnung von macOS, sofort nach dem Beenden oder Absturz von Hop und nach 90 Sekunden, wenn Hop nicht mehr reagiert.\n\nUpdates warten, bis Deckelmodus und manuelle Lüftersteuerung aus sind. den Mac auf eine feste, belüftete Fläche stellen."
        case .es: text = "mantiene el Mac despierto de 15 minutos a ∞. «la pantalla sigue encendida» mantiene también la pantalla iluminada.\n\n{sym:lid} el botón de tapa activa o desactiva el modo con tapa cerrada independientemente de Awake. no selecciona ∞ ni cambia el temporizador. ámbar significa activo.\n\ncon la tapa cerrada, el modo termina al vencer el tiempo de reposo del sistema si ninguna app mantiene el Mac despierto. macOS decide cuándo dormir; el modo de ventiladores se conserva.\n\nel modo funciona con un servicio en segundo plano que se autoriza una vez en Ajustes del Sistema. el servicio restablece por sí solo el reposo y el control de ventiladores: con un 10% de batería sin corriente, ante una alerta de calor de macOS, justo después de que Hop se cierre o falle, y tras 90 segundos si Hop deja de responder.\n\nlas actualizaciones esperan a que ambos controles estén desactivados. usa el Mac sobre una superficie firme y ventilada."
        case .pt: text = "mantém o Mac acordado de 15 minutos a ∞. «o ecrã fica ligado» mantém também o ecrã aceso.\n\n{sym:lid} o botão da tampa liga ou desliga o modo de tampa fechada independentemente de Awake. não seleciona ∞ nem altera o temporizador. âmbar significa ativo.\n\ncom a tampa fechada, o modo termina após o tempo de repouso do sistema se nenhuma app mantiver o Mac acordado. o macOS decide quando dormir; o modo das ventoinhas mantém-se.\n\no modo funciona através de um serviço em segundo plano autorizado uma vez nas Definições do Sistema. o serviço repõe sozinho o repouso e o controlo das ventoinhas: com 10% de bateria sem corrente, perante um aviso de calor do macOS, logo após o Hop fechar ou falhar, e após 90 segundos se o Hop deixar de responder.\n\nas atualizações aguardam que ambos os controlos sejam desligados. usa o Mac numa superfície firme e ventilada."
        case .fr: text = "garde le Mac éveillé de 15 minutes à ∞. «l’écran reste allumé» garde aussi l’écran éclairé.\n\n{sym:lid} le bouton du capot active ou désactive le mode capot fermé indépendamment d’Awake. il ne sélectionne pas ∞ et ne modifie pas le minuteur. ambre signifie actif.\n\ncapot fermé, le mode s’arrête après le délai de veille du système si aucune app ne garde le Mac éveillé. macOS décide ensuite de la veille ; le mode des ventilateurs est conservé.\n\nce mode passe par un service d’arrière-plan autorisé une fois dans les Réglages Système. le service rétablit de lui-même la veille et le contrôle des ventilateurs : à 10% de batterie sans secteur, en cas d’alerte de chaleur de macOS, dès que Hop quitte ou plante, et après 90 secondes si Hop ne répond plus.\n\nles mises à jour attendent l’arrêt des deux contrôles. posez le Mac sur une surface ferme et ventilée."
        case .it: text = "tiene sveglio il Mac da 15 minuti a ∞. «lo schermo resta acceso» mantiene acceso anche lo schermo.\n\n{sym:lid} il pulsante del coperchio attiva o disattiva il modo a coperchio chiuso indipendentemente da Awake. non seleziona ∞ e non cambia il timer. ambra significa attivo.\n\na coperchio chiuso, il modo termina dopo il tempo di sonno del sistema se nessuna app tiene sveglio il Mac. macOS decide quando dormire; il modo delle ventole rimane.\n\nla modalità passa da un servizio in background autorizzato una volta nelle Impostazioni di Sistema. il servizio ripristina da solo sonno e controllo delle ventole: al 10% di batteria senza alimentazione, con un avviso di calore di macOS, subito dopo la chiusura o un crash di Hop, e dopo 90 secondi se Hop non risponde più.\n\ngli aggiornamenti attendono che entrambi i controlli siano spenti. usa il Mac su una superficie solida e ventilata."
        case .zh: text = "让 Mac 保持唤醒 15 分钟至无限。“屏幕常亮”也会保持屏幕开启。\n\n{sym:lid} 盖子按钮独立于 Awake 开关合盖模式，不会选择 ∞ 或更改计时器。琥珀色表示已开启。\n\n合盖时，若没有应用阻止睡眠，模式会在系统空闲睡眠时限后关闭。随后由 macOS 决定何时睡眠；风扇模式保持不变。\n\n该模式通过一项后台服务运行，只需在系统设置中允许一次。服务会自行恢复睡眠和风扇控制：未接电源且电量降到 10% 时、macOS 报告过热时、Hop 退出或崩溃后立即，以及 Hop 90 秒无响应时。\n\n更新会等到合盖模式和手动风扇控制关闭。请将 Mac 放在坚固、通风的表面上。"
        case .ja: text = "Mac を15分から無制限まで起動したままにします。「画面を消さない」は画面も点灯させます。\n\n{sym:lid} ふたのボタンは Awake とは独立して、ふたを閉じたまま動作するモードを切り替えます。∞ を選んだりタイマーを変更したりしません。アンバーは有効です。\n\nふたを閉じた状態で、アプリがスリープを防いでいなければ、システムの待機時間後にモードを解除します。その後のスリープは macOS が判断し、ファンモードは維持します。\n\nこのモードはバックグラウンドサービスで動き、システム設定で一度だけ許可します。サービスは自動でスリープとファン制御を戻します：電源なしでバッテリーが10%になったとき、macOSが高温を知らせたとき、Hopが終了またはクラッシュした直後、Hopが90秒応答しないとき。\n\n更新はふたモードと手動ファン制御の解除を待ちます。Mac は硬く通気のよい面に置いてください。"
        case .nl: text = "houdt de Mac wakker van 15 minuten tot ∞. „scherm blijft aan” laat ook het scherm branden.\n\n{sym:lid} de dekselknop schakelt de gesloten-dekselmodus onafhankelijk van Awake. hij kiest geen ∞ en verandert de timer niet. amber betekent actief.\n\nmet gesloten deksel stopt de modus na de systeemslaaptimer als geen app de Mac wakker houdt. macOS bepaalt daarna de slaap; de ventilatormodus blijft behouden.\n\nde modus loopt via een achtergronddienst die één keer in Systeeminstellingen wordt toegestaan. de dienst herstelt zelf slaap en ventilatorbesturing: bij 10% batterij zonder netstroom, bij een hittemelding van macOS, direct nadat Hop stopt of crasht, en na 90 seconden als Hop niet meer reageert.\n\nupdates wachten tot beide regelingen uit zijn. zet de Mac op een stevige, geventileerde ondergrond."
        case .ko: text = "Mac을 15분부터 무제한으로 깨어 있게 합니다. “화면 유지”는 화면도 켜 둡니다.\n\n{sym:lid} 덮개 버튼은 Awake와 별개로 덮개를 닫고 사용하는 모드를 켜거나 끕니다. ∞를 선택하거나 타이머를 변경하지 않습니다. 호박색은 활성 상태입니다.\n\n덮개를 닫은 상태에서 앱이 잠자기를 막지 않으면 시스템 대기 시간이 지난 후 모드가 꺼집니다. 이후 잠자기는 macOS가 결정하며 팬 모드는 유지됩니다.\n\n이 모드는 시스템 설정에서 한 번 허용하는 백그라운드 서비스로 작동합니다. 서비스는 잠자기와 팬 제어를 스스로 되돌립니다: 전원 없이 배터리가 10%가 될 때, macOS가 과열을 알릴 때, Hop이 종료되거나 충돌한 직후, Hop이 90초 동안 응답하지 않을 때.\n\n업데이트는 덮개 모드와 수동 팬 제어가 꺼질 때까지 기다립니다. Mac을 단단하고 통풍이 잘되는 곳에 놓으세요."
        case .th: text = "ทำให้ Mac ตื่นตั้งแต่ 15 นาทีถึงไม่จำกัด “เปิดหน้าจอไว้” จะให้หน้าจอสว่างด้วย\n\n{sym:lid} ปุ่มฝาเปิดหรือปิดโหมดปิดฝาทำงานแยกจาก Awake ไม่เลือก ∞ หรือเปลี่ยนตัวจับเวลา สีอำพันหมายถึงกำลังทำงาน\n\nเมื่อปิดฝา โหมดจะหยุดตามเวลาพักของระบบหากไม่มีแอปป้องกันการพัก จากนั้น macOS จะตัดสินใจเรื่องการพัก โดยคงโหมดพัดลมไว้\n\nโหมดนี้ทำงานผ่านบริการเบื้องหลังที่อนุญาตครั้งเดียวในการตั้งค่าระบบ บริการจะคืนการพักเครื่องและการควบคุมพัดลมเอง: เมื่อแบตเตอรี่เหลือ 10% ขณะไม่เสียบไฟ เมื่อ macOS แจ้งว่าร้อนเกิน ทันทีที่ Hop ปิดหรือขัดข้อง และหลัง 90 วินาทีหาก Hop หยุดตอบสนอง\n\nการอัปเดตรอให้ปิดโหมดฝาและการควบคุมพัดลมด้วยตนเอง วาง Mac บนพื้นผิวแข็งที่อากาศถ่ายเทได้"
        case .vi: text = "giữ Mac thức từ 15 phút đến ∞. “giữ màn hình sáng” cũng giữ màn hình bật.\n\n{sym:lid} nút nắp bật hoặc tắt chế độ đóng nắp độc lập với Awake. nút không chọn ∞ hay thay đổi bộ hẹn giờ. màu hổ phách nghĩa là đang bật.\n\nkhi đóng nắp, chế độ tắt sau thời gian ngủ của hệ thống nếu không có ứng dụng giữ Mac thức. macOS quyết định khi nào ngủ; chế độ quạt được giữ nguyên.\n\nchế độ chạy qua một dịch vụ nền được cho phép một lần trong Cài đặt hệ thống. dịch vụ tự khôi phục chế độ ngủ và điều khiển quạt: khi pin còn 10% lúc không cắm điện, khi macOS báo quá nóng, ngay khi Hop thoát hoặc bị lỗi, và sau 90 giây nếu Hop ngừng phản hồi.\n\ncập nhật chờ hai chế độ được tắt. đặt Mac trên bề mặt cứng và thông thoáng."
        case .hi: text = "Mac को 15 मिनट से ∞ तक जागृत रखता है। “स्क्रीन चालू रहे” स्क्रीन भी जलाए रखता है।\n\n{sym:lid} ढक्कन बटन Awake से स्वतंत्र रूप से बंद ढक्कन वाला मोड चालू या बंद करता है। यह ∞ नहीं चुनता और टाइमर नहीं बदलता। अंबर रंग सक्रिय होने का संकेत है।\n\nढक्कन बंद होने पर, कोई ऐप Mac को जागृत न रखे तो सिस्टम के निष्क्रियता समय के बाद यह मोड बंद होता है। फिर नींद का निर्णय macOS करता है; पंखे का मोड बना रहता है।\n\nयह मोड एक बैकग्राउंड सेवा से चलता है, जिसे सिस्टम सेटिंग्स में एक बार अनुमति दी जाती है। सेवा अपने आप नींद और पंखे का नियंत्रण लौटा देती है: बिजली के बिना बैटरी 10% होने पर, macOS की गर्मी की चेतावनी पर, Hop के बंद या क्रैश होते ही, और Hop के 90 सेकंड तक जवाब न देने पर।\n\nअपडेट दोनों नियंत्रण बंद होने की प्रतीक्षा करता है। Mac को सख्त, हवादार सतह पर रखें।"
        case .id: text = "menjaga Mac tetap terjaga dari 15 menit hingga ∞. “layar tetap menyala” juga menjaga layar tetap terang.\n\n{sym:lid} tombol tutup mengaktifkan atau mematikan mode tutup tertutup secara terpisah dari Awake. tombol ini tidak memilih ∞ atau mengubah timer. kuning berarti aktif.\n\nsaat tutup tertutup, mode mati setelah waktu tidur sistem jika tidak ada aplikasi yang menjaga Mac terjaga. macOS lalu menentukan waktu tidur; mode kipas tetap sama.\n\nmode ini berjalan lewat layanan latar yang diizinkan sekali di Pengaturan Sistem. layanan memulihkan tidur dan kendali kipas dengan sendirinya: saat baterai 10% tanpa daya listrik, saat macOS melaporkan panas berlebih, segera setelah Hop ditutup atau crash, dan setelah 90 detik jika Hop berhenti merespons.\n\npembaruan menunggu kedua kendali dimatikan. letakkan Mac di permukaan keras dengan ventilasi baik."
        case .tr: text = "Mac’i 15 dakikadan ∞’a kadar uyanık tutar. “ekran açık kalsın” ekranı da açık tutar.\n\n{sym:lid} kapak düğmesi kapalı kapak modunu Awake’den bağımsız açıp kapatır. ∞ seçmez ve zamanlayıcıyı değiştirmez. kehribar etkin demektir.\n\nkapak kapalıyken hiçbir uygulama Mac’i uyanık tutmuyorsa sistemin uyku süresi sonunda mod kapanır. ardından uykuya macOS karar verir; fan modu korunur.\n\nmod, Sistem Ayarları’nda bir kez onaylanan bir arka plan hizmetiyle çalışır. hizmet uykuyu ve fan kontrolünü kendiliğinden geri yükler: prizde değilken pil %10’a düşünce, macOS aşırı ısı bildirince, Hop kapanır ya da çökerse hemen, Hop yanıt vermeyi keserse 90 saniye sonra.\n\ngüncellemeler iki kontrol de kapanana kadar bekler. Mac’i sağlam, havalandırılan bir yüzeye koyun."
        case .pl: text = "utrzymuje Maca w stanie czuwania od 15 minut do ∞. „ekran pozostaje włączony” utrzymuje też podświetlenie.\n\n{sym:lid} przycisk pokrywy przełącza tryb zamkniętej pokrywy niezależnie od Awake. nie wybiera ∞ ani nie zmienia minutnika. bursztyn oznacza aktywność.\n\nprzy zamkniętej pokrywie tryb kończy się po systemowym czasie bezczynności, jeśli żadna aplikacja nie utrzymuje Maca w czuwaniu. macOS decyduje o uśpieniu; tryb wentylatorów pozostaje.\n\ntryb działa przez usługę w tle, zatwierdzaną raz w Ustawieniach systemowych. usługa sama przywraca sen i sterowanie wentylatorami: przy 10% baterii bez zasilania, przy ostrzeżeniu macOS o przegrzaniu, zaraz po zamknięciu lub awarii Hop oraz po 90 sekundach, gdy Hop przestanie odpowiadać.\n\naktualizacje czekają na wyłączenie obu funkcji. ustaw Maca na twardej, wentylowanej powierzchni."
        case .ar: text = "يبقي Mac مستيقظاً من 15 دقيقة إلى ∞. خيار إبقاء الشاشة مضاءة يبقي الشاشة أيضاً قيد التشغيل.\n\n{sym:lid} زر الغطاء يفعّل أو يوقف وضع الغطاء المغلق بشكل مستقل عن Awake. لا يختار ∞ ولا يغيّر المؤقت. الكهرماني يعني أنه مفعّل.\n\nعند إغلاق الغطاء، يتوقف الوضع بعد مهلة سكون النظام إذا لم يمنع أي تطبيق السكون. يقرر macOS بعدها موعد السكون، ويبقى وضع المراوح كما هو.\n\nيعمل الوضع عبر خدمة في الخلفية تُعتمد مرة واحدة في إعدادات النظام. تعيد الخدمة السكون والتحكم في المراوح من تلقاء نفسها: عند 10% من البطارية دون كهرباء، وعند تحذير macOS من الحرارة، وفور خروج Hop أو تعطله، وبعد 90 ثانية إذا توقف Hop عن الاستجابة.\n\nتنتظر التحديثات إيقاف وضعي الغطاء والتحكم اليدوي بالمراوح. ضع Mac على سطح ثابت وجيد التهوية."
        case .he: text = "משאיר את ה‑Mac ער מ־15 דקות עד ∞. האפשרות להשאיר מסך דולק משאירה גם את התצוגה פעילה.\n\n{sym:lid} כפתור המכסה מפעיל ומכבה את מצב המכסה הסגור בנפרד מ‑Awake. הוא לא בוחר ∞ ולא משנה את הטיימר. ענבר מסמן פעילות.\n\nכשהמכסה סגור, המצב נכבה לאחר זמן ההמתנה לשינה של המערכת אם אין יישום שמשאיר את ה‑Mac ער. macOS מחליט אז על השינה, ומצב המאווררים נשמר.\n\nהמצב פועל דרך שירות רקע שמאשרים פעם אחת בהגדרות המערכת. השירות מחזיר בעצמו את השינה ואת שליטת המאווררים: ב־10% סוללה בלי חשמל, באזהרת חום של macOS, מיד כש־Hop נסגר או קורס, ואחרי 90 שניות אם Hop מפסיק להגיב.\n\nעדכונים ממתינים לכיבוי מצב המכסה והשליטה הידנית במאווררים. הנח את ה‑Mac על משטח קשיח ומאוורר."
        case .fa: text = "از ۱۵ دقیقه تا ∞، Mac را بیدار نگه می‌دارد. گزینهٔ روشن ماندن صفحه، نمایشگر را هم روشن نگه می‌دارد.\n\n{sym:lid} دکمهٔ در، حالت درِ بسته را مستقل از Awake روشن یا خاموش می‌کند. ∞ را انتخاب نمی‌کند و زمان‌سنج را تغییر نمی‌دهد. کهربایی یعنی فعال است.\n\nبا درِ بسته، اگر برنامه‌ای Mac را بیدار نگه ندارد، پس از مهلت خواب سیستم این حالت خاموش می‌شود. سپس macOS دربارهٔ خواب تصمیم می‌گیرد؛ حالت فن حفظ می‌شود.\n\nاین حالت با یک سرویس پس‌زمینه کار می‌کند که یک بار در تنظیمات سیستم تأیید می‌شود. سرویس خودش خواب و کنترل فن را بازمی‌گرداند: با باتری ۱۰٪ بدون برق، با هشدار گرمای macOS، بلافاصله پس از خروج یا خرابی Hop و پس از ۹۰ ثانیه اگر Hop پاسخ ندهد.\n\nبه‌روزرسانی منتظر خاموش شدن حالت در و کنترل دستی فن می‌ماند. Mac را روی سطح سفت با تهویهٔ مناسب بگذارید."
        case .ur: text = "آپ کے Mac کو ۱۵ منٹ سے ∞ تک جاگتا رکھتا ہے۔ اسکرین روشن رکھنے کا اختیار اسکرین بھی چلائے رکھتا ہے۔\n\n{sym:lid} ڈھکن کا بٹن Awake سے الگ بند ڈھکن کا موڈ چلاتا یا بند کرتا ہے۔ یہ ∞ منتخب نہیں کرتا اور ٹائمر نہیں بدلتا۔ عنبری رنگ فعال ہونے کی علامت ہے۔\n\nڈھکن بند ہونے پر، کوئی ایپ Mac کو جاگتا نہ رکھے تو سسٹم کے مقررہ وقت کے بعد یہ موڈ بند ہوتا ہے۔ پھر macOS نیند کا فیصلہ کرتا ہے؛ پنکھے کا موڈ برقرار رہتا ہے۔\n\nیہ موڈ ایک پس منظر سروس سے چلتا ہے جسے سسٹم سیٹنگز میں ایک بار منظوری دی جاتی ہے۔ سروس خود نیند اور پنکھے کا کنٹرول بحال کرتی ہے: بجلی کے بغیر بیٹری ۱۰٪ ہونے پر، macOS کی گرمی کی تنبیہ پر، Hop کے بند یا کریش ہوتے ہی، اور Hop کے ۹۰ سیکنڈ جواب نہ دینے پر۔\n\nاپڈیٹ دونوں کنٹرول بند ہونے کا انتظار کرتا ہے۔ Mac کو سخت اور ہوادار سطح پر رکھیں۔"
        case .sr: text = "држи Mac будним од 15 минута до ∞. „екран остаје укључен” држи и екран осветљеним.\n\n{sym:lid} дугме поклопца укључује и искључује режим затвореног поклопца независно од Awake. не бира ∞ и не мења тајмер. ћилибарна значи активно.\n\nса затвореним поклопцем, режим се искључује по системском року неактивности ако ниједна апликација не држи Mac будним. macOS затим одлучује о спавању; режим вентилатора остаје.\n\nрежим ради преко позадинске услуге која се једном одобрава у Подешавањима система. услуга сама враћа спавање и контролу вентилатора: на 10% батерије без струје, уз macOS упозорење о прегревању, одмах после изласка или пада Hop-а и после 90 секунди ако Hop престане да одговара.\n\nажурирања чекају да се оба режима искључе. постави Mac на чврсту и проветрену површину."
        }
        return HangingWords.glued(text, shortWords: shortWords(lang), trailing: trailingWords(lang))
    }

    static func gluedPluginText(_ text: String, _ lang: AppLanguage) -> String {
        HangingWords.glued(text, shortWords: shortWords(lang), trailing: trailingWords(lang))
    }

    static func patch254Text(_ lang: AppLanguage) -> String {
        let text: String
        switch lang {
        case .en: text = "Battery temperature is hidden when unavailable. Charge and charging status stay visible."
        case .ru: text = "Недоступная температура батареи скрыта. Заряд и состояние зарядки остаются видимыми."
        case .de: text = "Fehlende Akkutemperatur wird ausgeblendet. Ladestand und Ladezustand bleiben sichtbar."
        case .es: text = "Se oculta la temperatura de batería no disponible. La carga y su estado siguen visibles."
        case .pt: text = "A temperatura da bateria fica oculta quando indisponível. A carga e seu estado continuam visíveis."
        case .fr: text = "La température de la batterie est masquée si elle manque. La charge et son état restent visibles."
        case .it: text = "La temperatura della batteria viene nascosta se non disponibile. Carica e stato di ricarica restano visibili."
        case .zh: text = "电池温度不可用时会隐藏，电量和充电状态仍然显示。"
        case .ja: text = "バッテリー温度を取得できない場合は非表示にします。残量と充電状態は引き続き表示します。"
        case .nl: text = "De batterijtemperatuur wordt verborgen als die ontbreekt. Lading en laadstatus blijven zichtbaar."
        case .ko: text = "배터리 온도를 읽을 수 없으면 숨깁니다. 배터리 잔량과 충전 상태는 계속 표시됩니다."
        case .th: text = "ซ่อนอุณหภูมิแบตเตอรี่เมื่อไม่มีข้อมูล โดยยังแสดงระดับแบตเตอรี่และสถานะการชาร์จ"
        case .vi: text = "Ẩn nhiệt độ pin khi không có dữ liệu. Mức pin và trạng thái sạc vẫn hiển thị."
        case .hi: text = "बैटरी का तापमान उपलब्ध न होने पर छिपा रहता है। चार्ज और चार्जिंग की स्थिति दिखाई देती है।"
        case .id: text = "Suhu baterai disembunyikan jika tidak tersedia. Daya dan status pengisian tetap terlihat."
        case .tr: text = "Pil sıcaklığı okunamıyorsa gizlenir. Pil yüzdesi ve şarj durumu görünür kalır."
        case .pl: text = "Niedostępna temperatura baterii jest ukryta. Poziom baterii i stan ładowania pozostają widoczne."
        case .ar: text = "تُخفى حرارة البطارية عند عدم توفرها. تبقى نسبة الشحن وحالة الشحن ظاهرتين."
        case .he: text = "טמפרטורת הסוללה מוסתרת כשאינה זמינה. אחוז הסוללה ומצב הטעינה נשארים גלויים."
        case .fa: text = "دمای باتری در صورت نبود داده پنهان می‌شود. درصد باتری و وضعیت شارژ همچنان نمایش داده می‌شوند."
        case .ur: text = "بیٹری کا درجہ حرارت دستیاب نہ ہو تو چھپا رہتا ہے۔ چارج اور چارجنگ کی حالت دکھائی دیتی ہے۔"
        case .sr: text = "Недоступна температура батерије је скривена. Ниво батерије и статус пуњења остају видљиви."
        }
        return patchNewsText(text, lang: lang)
    }

    static func patch263Text(_ lang: AppLanguage) -> [String] {
        let text: [String]
        switch lang {
        case .en: text = ["Clipboard: an expanded list can always be collapsed again.", "Monitor: on Apple Silicon the processor temperature comes from the core sensors, the same as in the cooling window, and graphics have their own reading.", "Monitor: the disk row can show free space instead of used."]
        case .ru: text = ["Буфер обмена: развёрнутый список всегда можно свернуть обратно.", "Монитор: на Apple Silicon температура процессора берётся с датчиков ядер, как в окне охлаждения, а у графики теперь своя цифра.", "Монитор: в строке диска можно показывать свободное место вместо занятого."]
        case .de: text = ["Zwischenablage: Eine ausgeklappte Liste lässt sich jederzeit wieder einklappen.", "Monitor: Auf Apple Silicon stammt die Prozessortemperatur von den Kernsensoren, genau wie im Kühlungsfenster. Die Grafik hat einen eigenen Messwert.", "Monitor: Die Zeile „Disk“ kann freien statt belegten Speicherplatz anzeigen."]
        case .es: text = ["Portapapeles: una lista desplegada siempre se puede volver a contraer.", "Monitor: en Apple Silicon la temperatura del procesador viene de los sensores de los núcleos, igual que en la ventana de refrigeración, y los gráficos tienen su propia lectura.", "Monitor: la fila del disco puede mostrar el espacio libre en vez del usado."]
        case .pt: text = ["Área de transferência: uma lista expandida sempre pode ser recolhida de novo.", "Monitor: no Apple Silicon a temperatura do processador vem dos sensores dos núcleos, como na janela de resfriamento, e os gráficos têm leitura própria.", "Monitor: a linha do disco pode mostrar o espaço livre em vez do usado."]
        case .fr: text = ["Presse-papiers : une liste dépliée peut toujours être repliée.", "Moniteur : sur Apple Silicon, la température du processeur provient des capteurs des cœurs, comme dans la fenêtre de refroidissement, et la puce graphique a sa propre mesure.", "Moniteur : la ligne du disque peut afficher l'espace libre au lieu de l'espace utilisé."]
        case .it: text = ["Appunti: un elenco espanso si può sempre comprimere di nuovo.", "Monitor: su Apple Silicon la temperatura del processore arriva dai sensori dei core, come nella finestra di raffreddamento, e la grafica ha una lettura propria.", "Monitor: la riga del disco può mostrare lo spazio libero invece di quello usato."]
        case .zh: text = ["剪贴板：展开的列表随时可以重新收起。", "监视器：在 Apple Silicon 上，处理器温度取自核心传感器，与散热窗口一致；图形处理器有单独的读数。", "监视器：磁盘一行可以显示可用空间，而不是已用空间。"]
        case .ja: text = ["クリップボード: 展開したリストをいつでも折りたためます。", "モニター: Apple Silicon では、プロセッサの温度を冷却ウインドウと同じくコアのセンサーから取得し、グラフィックスの温度は別に表示します。", "モニター: ディスクの行に、使用量の代わりに空き容量を表示できます。"]
        case .nl: text = ["Klembord: een uitgeklapte lijst kan altijd weer worden ingeklapt.", "Monitor: op Apple Silicon komt de processortemperatuur van de kernsensoren, net als in het koelvenster, en de grafische chip heeft een eigen meting.", "Monitor: de schijfregel kan vrije ruimte tonen in plaats van gebruikte."]
        case .ko: text = ["클립보드: 펼친 목록을 언제든지 다시 접을 수 있습니다.", "모니터: Apple Silicon에서 프로세서 온도를 냉각 창과 같이 코어 센서에서 읽고, 그래픽 온도는 따로 표시합니다.", "모니터: 디스크 행에 사용한 공간 대신 남은 공간을 표시할 수 있습니다."]
        case .th: text = ["คลิปบอร์ด: รายการที่ขยายไว้ยุบกลับได้เสมอ", "มอนิเตอร์: บน Apple Silicon อุณหภูมิโปรเซสเซอร์มาจากเซ็นเซอร์ของคอร์ เหมือนในหน้าต่างระบายความร้อน และกราฟิกมีค่าของตัวเอง", "มอนิเตอร์: แถวดิสก์แสดงพื้นที่ว่างแทนพื้นที่ที่ใช้ไปได้"]
        case .vi: text = ["Bảng nhớ tạm: danh sách đã mở rộng luôn có thể thu gọn lại.", "Theo dõi: trên Apple Silicon, nhiệt độ bộ xử lý lấy từ cảm biến của các nhân, giống như trong cửa sổ làm mát, còn đồ họa có số đo riêng.", "Theo dõi: dòng ổ đĩa có thể hiện dung lượng còn trống thay cho dung lượng đã dùng."]
        case .hi: text = ["क्लिपबोर्ड: खुली हुई सूची को हमेशा वापस समेटा जा सकता है।", "मॉनिटर: Apple Silicon पर प्रोसेसर का तापमान कोर के सेंसर से आता है, जैसे कूलिंग विंडो में, और ग्राफ़िक्स की अपनी अलग रीडिंग है।", "मॉनिटर: डिस्क की पंक्ति इस्तेमाल हुई जगह के बजाय खाली जगह दिखा सकती है।"]
        case .id: text = ["Papan klip: daftar yang dibentangkan selalu bisa diciutkan lagi.", "Monitor: di Apple Silicon suhu prosesor berasal dari sensor inti, sama seperti di jendela pendinginan, dan grafis punya angka sendiri.", "Monitor: baris disk bisa menampilkan ruang kosong, bukan ruang terpakai."]
        case .tr: text = ["Pano: genişletilen liste her zaman yeniden daraltılabilir.", "Monitör: Apple Silicon'da işlemci sıcaklığı, soğutma penceresindeki gibi çekirdek sensörlerinden gelir; grafik biriminin kendi değeri var.", "Monitör: disk satırı kullanılan alan yerine boş alanı gösterebilir."]
        case .pl: text = ["Schowek: rozwiniętą listę zawsze można z powrotem zwinąć.", "Monitor: na Apple Silicon temperatura procesora pochodzi z czujników rdzeni, tak jak w oknie chłodzenia, a grafika ma własny odczyt.", "Monitor: wiersz dysku może pokazywać wolne miejsce zamiast zajętego."]
        case .sr: text = ["Остава: проширену листу увек можете поново да скупите.", "Монитор: на Apple Silicon температура процесора долази са сензора језгара, као у прозору за хлађење, а графика има своје мерење.", "Монитор: ред диска може да приказује слободан простор уместо заузетог."]
        case .ar: text = ["الحافظة: يمكن دائمًا طي القائمة الموسّعة من جديد.", "المراقب: على Apple Silicon تأتي حرارة المعالج من مستشعرات الأنوية، كما في نافذة التبريد، وللرسوميات قراءة خاصة بها.", "المراقب: يمكن لسطر القرص أن يعرض المساحة الحرة بدل المستخدمة."]
        case .he: text = ["לוח העתקה: רשימה מורחבת אפשר תמיד לכווץ בחזרה.", "מוניטור: ב-Apple Silicon טמפרטורת המעבד מגיעה מחיישני הליבות, כמו בחלון הקירור, ולגרפיקה יש מדידה משלה.", "מוניטור: שורת הדיסק יכולה להציג שטח פנוי במקום שטח בשימוש."]
        case .fa: text = ["کلیپ‌بورد: فهرست بازشده را همیشه می‌توان دوباره جمع کرد.", "پایشگر: در Apple Silicon دمای پردازنده از حسگرهای هسته‌ها می‌آید، مانند پنجرهٔ خنک‌سازی، و گرافیک عدد جداگانه‌ای دارد.", "پایشگر: ردیف دیسک می‌تواند به‌جای فضای استفاده‌شده، فضای آزاد را نشان دهد."]
        case .ur: text = ["کلپ بورڈ: کھلی ہوئی فہرست ہمیشہ دوبارہ سمیٹی جا سکتی ہے۔", "مانیٹر: Apple Silicon پر پروسیسر کا درجۂ حرارت کور کے سینسرز سے آتا ہے، جیسے کولنگ ونڈو میں، اور گرافکس کی اپنی ریڈنگ ہے۔", "مانیٹر: ڈسک کی قطار استعمال شدہ جگہ کے بجائے خالی جگہ دکھا سکتی ہے۔"]
        }
        return text.map { patchNewsText($0, lang: lang) }
    }

    static func patch262Text(_ lang: AppLanguage) -> [String] {
        let text: [String]
        switch lang {
        case .en: text = ["First-run wizard: Skip leads to one summary screen with everything that is on, and the new hotkeys step has a master switch, so the panel key can be turned off.", "Settings → Automation connects an AI agent (Claude Code, Codex, Cursor, VS Code and other programs): Hop shows the ready command or config block, and the agent can then set timers, add tasks and turn the tracker on. It works through hopctl mcp, an MCP server.", "Tracker: export your history as CSV or JSON.", "Settings and the handbook have search, and there is a command palette.", "Small fixes: names on the shelf fit under their icons, and the agent bridge uses less CPU."]
        case .ru: text = ["Мастер первого запуска: «Пропустить» ведёт на один экран-итог со всем, что включено, а в новом шаге горячих клавиш есть общий переключатель, так что клавишу панели можно выключить.", "Настройки → «Автоматизация» подключают ИИ-агента (Claude Code, Codex, Cursor, VS Code и другие программы): Hop показывает готовую команду или блок настроек, а агент потом ставит таймеры, добавляет задачи и включает трекер. Работает через hopctl mcp, MCP-сервер.", "Трекер: историю можно выгрузить в CSV или JSON.", "В настройках и справочнике появился поиск, а ещё есть палитра команд.", "Мелочи: подписи на полке помещаются под значками, а мост агентов меньше нагружает процессор."]
        case .de: text = ["Einrichtungsassistent: „Überspringen“ führt zu einer Übersicht mit allem, was aktiviert ist, und der neue Schritt für Tastenkürzel hat einen Hauptschalter, sodass sich die Panel-Taste ausschalten lässt.", "Einstellungen → Automatisierung verbindet einen KI-Agenten (Claude Code, Codex, Cursor, VS Code und andere Programme): Hop zeigt den fertigen Befehl bzw. den Konfigurationsblock, und der Agent kann dann Timer stellen, Aufgaben anlegen und den Tracker einschalten. Das läuft über hopctl mcp, einen MCP-Server.", "Tracker: Der Verlauf lässt sich als CSV oder JSON exportieren.", "Einstellungen und Handbuch lassen sich durchsuchen. Neu ist außerdem eine Palette für Befehle.", "Kleinigkeiten: Namen im Ablagefach passen unter ihre Symbole, und die Brücke für Agenten belastet den Prozessor weniger."]
        case .es: text = ["Asistente de primer inicio: «Omitir» lleva a una pantalla de resumen con todo lo activado, y el nuevo paso de atajos tiene un interruptor general, así que la tecla del panel se puede desactivar.", "Ajustes → Automatización conecta un agente de IA (Claude Code, Codex, Cursor, VS Code y otros programas): Hop muestra el comando o bloque de configuración listo, y el agente puede poner temporizadores, añadir tareas y activar el rastreador. Funciona con hopctl mcp, un servidor MCP.", "Rastreador: exporta tu historial en CSV o JSON.", "Los ajustes y el manual tienen búsqueda, y hay una paleta de comandos.", "Detalles: los nombres de la bandeja caben bajo sus iconos y el puente de agentes consume menos CPU."]
        case .pt: text = ["Assistente de primeira execução: «Pular» leva a uma tela de resumo com tudo que está ativado, e o novo passo de atalhos tem um interruptor geral, então a tecla do painel pode ser desligada.", "Ajustes → Automação conecta um agente de IA (Claude Code, Codex, Cursor, VS Code e outros programas): o Hop mostra o comando ou bloco de configuração pronto, e o agente pode então criar timers, adicionar tarefas e ligar o rastreador. Funciona com hopctl mcp, um servidor MCP.", "Rastreador: exporte seu histórico em CSV ou JSON.", "Os ajustes e o manual têm busca, e há uma paleta de comandos.", "Detalhes: os nomes na prateleira cabem sob os ícones e a ponte de agentes usa menos CPU."]
        case .fr: text = ["Assistant de premier lancement : « Passer » mène à un écran récapitulatif de tout ce qui est activé, et la nouvelle étape des raccourcis a un interrupteur général, donc la touche du panneau peut être désactivée.", "Réglages → Automatisation connecte un agent IA (Claude Code, Codex, Cursor, VS Code et d'autres programmes) : Hop affiche la commande ou le bloc de configuration prêt à l'emploi, puis l'agent peut lancer des minuteurs, ajouter des tâches et activer le suivi. Cela passe par hopctl mcp, un serveur MCP.", "Suivi : exportez votre historique en CSV ou en JSON.", "Les réglages et le manuel ont une recherche, et il y a une palette de commandes.", "Détails : les noms sur l'étagère tiennent sous leurs icônes et le pont des agents sollicite moins le processeur."]
        case .it: text = ["Procedura di primo avvio: «Salta» porta a una schermata di riepilogo con tutto ciò che è attivo, e il nuovo passaggio delle scorciatoie ha un interruttore generale, così il tasto del pannello si può disattivare.", "Impostazioni → Automazione collega un agente IA (Claude Code, Codex, Cursor, VS Code e altri programmi): Hop mostra il comando o il blocco di configurazione pronto, poi l'agente può impostare timer, aggiungere attività e attivare il tracker. Funziona con hopctl mcp, un server MCP.", "Tracker: esporta la cronologia in CSV o JSON.", "Impostazioni e guida hanno la ricerca, e c'è una tavolozza dei comandi.", "Dettagli: i nomi sullo scaffale stanno sotto le icone e il ponte degli agenti usa meno CPU."]
        case .zh: text = ["首次启动向导：点“跳过”会进入一个汇总页，列出所有已开启的内容；新的快捷键步骤带有总开关，面板快捷键可以关闭。", "设置 → 自动化可连接 AI 智能体（Claude Code、Codex、Cursor、VS Code 等程序）：Hop 会给出现成的命令或配置块，之后智能体就能设置计时器、添加任务、开启追踪器。它通过 MCP 服务器 hopctl mcp 工作。", "追踪器：历史记录可导出为 CSV 或 JSON。", "设置和手册新增搜索，还有命令面板。", "小改进：货架上的名称能放进图标下方，智能体桥接占用的 CPU 更少。"]
        case .ja: text = ["初回セットアップ: 「スキップ」を押すと、オンになっている内容をまとめた画面が 1 つ開きます。新しいホットキーの手順には全体スイッチがあり、パネルのキーをオフにできます。", "設定 → 自動化で AI エージェント（Claude Code、Codex、Cursor、VS Code などのプログラム）を接続できます。Hop がそのまま使えるコマンドか設定ブロックを表示し、エージェントはタイマーの設定、タスクの追加、トラッカーのオンができます。MCP サーバーの hopctl mcp 経由で動きます。", "トラッカー: 履歴を CSV または JSON で書き出せます。", "設定とハンドブックに検索を追加し、コマンドパレットも使えます。", "細かな改善: シェルフの名前がアイコンの下に収まり、エージェントブリッジの CPU 負荷が下がりました。"]
        case .nl: text = ["Installatieassistent: „Overslaan” leidt naar één overzichtsscherm met alles wat aan staat, en de nieuwe stap voor sneltoetsen heeft een hoofdschakelaar, zodat de paneeltoets uit kan.", "Instellingen → Automatisering verbindt een AI-agent (Claude Code, Codex, Cursor, VS Code en andere programma's): Hop toont de kant-en-klare opdracht of het configuratieblok, en de agent kan daarna timers zetten, taken toevoegen en de tracker aanzetten. Dit werkt via hopctl mcp, een MCP-server.", "Tracker: exporteer je geschiedenis als CSV of JSON.", "Instellingen en handboek hebben zoeken, en er is een opdrachtenpalet.", "Kleinigheden: namen op de plank passen onder hun pictogrammen en de agentbrug belast de processor minder."]
        case .ko: text = ["첫 실행 마법사: ‘건너뛰기’를 누르면 켜진 항목을 모두 보여 주는 요약 화면 하나로 이동하고, 새 단축키 단계에는 전체 스위치가 있어 패널 키를 끌 수 있습니다.", "설정 → 자동화에서 AI 에이전트(Claude Code, Codex, Cursor, VS Code 등 프로그램)를 연결할 수 있습니다. Hop이 바로 쓸 수 있는 명령이나 설정 블록을 보여 주고, 이후 에이전트가 타이머를 설정하고 작업을 추가하고 트래커를 켤 수 있습니다. MCP 서버인 hopctl mcp로 동작합니다.", "트래커: 기록을 CSV 또는 JSON으로 내보낼 수 있습니다.", "설정과 사용 설명서에 검색이 생겼고, 명령 팔레트도 있습니다.", "소소한 개선: 선반의 이름이 아이콘 아래에 맞게 들어가고, 에이전트 브리지가 CPU를 덜 사용합니다."]
        case .th: text = ["ตัวช่วยตั้งค่าครั้งแรก: ปุ่ม “ข้าม” จะพาไปหน้าสรุปหน้าเดียวที่แสดงทุกอย่างที่เปิดอยู่ และขั้นตอนปุ่มลัดใหม่มีสวิตช์รวม จึงปิดปุ่มเรียกแผงได้", "การตั้งค่า → ระบบอัตโนมัติ เชื่อมต่อเอเจนต์ AI (Claude Code, Codex, Cursor, VS Code และโปรแกรมอื่น) ได้: Hop แสดงคำสั่งหรือบล็อกการตั้งค่าที่พร้อมใช้ จากนั้นเอเจนต์ตั้งตัวจับเวลา เพิ่มงาน และเปิดตัวติดตามได้ ทำงานผ่าน hopctl mcp ซึ่งเป็นเซิร์ฟเวอร์ MCP", "ตัวติดตาม: ส่งออกประวัติเป็น CSV หรือ JSON ได้", "การตั้งค่าและคู่มือมีการค้นหา และมีพาเล็ตคำสั่ง", "ปรับเล็กน้อย: ชื่อบนชั้นวางพอดีใต้ไอคอน และสะพานเอเจนต์ใช้ CPU น้อยลง"]
        case .vi: text = ["Trình hướng dẫn lần đầu: nút “Bỏ qua” dẫn đến một màn hình tóm tắt mọi thứ đang bật, và bước phím tắt mới có công tắc chung nên có thể tắt phím mở bảng.", "Cài đặt → Tự động hóa kết nối một tác tử AI (Claude Code, Codex, Cursor, VS Code và các chương trình khác): Hop hiện sẵn lệnh hoặc khối cấu hình, rồi tác tử có thể đặt hẹn giờ, thêm việc và bật trình theo dõi. Hoạt động qua hopctl mcp, một máy chủ MCP.", "Trình theo dõi: xuất lịch sử ra CSV hoặc JSON.", "Cài đặt và sổ tay có tìm kiếm, và có bảng lệnh.", "Chỉnh nhỏ: tên trên kệ nằm vừa dưới biểu tượng, và cầu nối tác tử tốn ít CPU hơn."]
        case .hi: text = ["पहली बार चलाने का विज़ार्ड: “छोड़ें” एक सार स्क्रीन पर ले जाता है जिसमें सब कुछ दिखता है जो चालू है, और हॉटकी के नए चरण में एक मुख्य स्विच है, इसलिए पैनल की कुंजी बंद की जा सकती है।", "सेटिंग → ऑटोमेशन से AI एजेंट (Claude Code, Codex, Cursor, VS Code और अन्य प्रोग्राम) जोड़ा जा सकता है: Hop तैयार कमांड या कॉन्फ़िग ब्लॉक दिखाता है, फिर एजेंट टाइमर लगा सकता है, काम जोड़ सकता है और ट्रैकर चालू कर सकता है। यह MCP सर्वर hopctl mcp से चलता है।", "ट्रैकर: इतिहास को CSV या JSON में निर्यात करें।", "सेटिंग और हैंडबुक में खोज है, और कमांड पैलेट भी है।", "छोटे सुधार: शेल्फ़ के नाम आइकन के नीचे समा जाते हैं, और एजेंट ब्रिज CPU पर कम बोझ डालता है।"]
        case .id: text = ["Wizard peluncuran pertama: “Lewati” membuka satu layar ringkasan berisi semua yang aktif, dan langkah pintasan baru punya sakelar utama sehingga tombol panel bisa dimatikan.", "Pengaturan → Otomatisasi menghubungkan agen AI (Claude Code, Codex, Cursor, VS Code, dan program lain): Hop menampilkan perintah atau blok konfigurasi siap pakai, lalu agen bisa memasang timer, menambah tugas, dan menyalakan pelacak. Berjalan lewat hopctl mcp, server MCP.", "Pelacak: ekspor riwayat sebagai CSV atau JSON.", "Pengaturan dan buku panduan punya pencarian, dan ada palet perintah.", "Perbaikan kecil: nama di rak muat di bawah ikonnya, dan jembatan agen memakai CPU lebih sedikit."]
        case .tr: text = ["İlk açılış sihirbazı: “Atla”, açık olan her şeyi gösteren tek bir özet ekranına götürür; yeni kısayol adımında genel bir anahtar var, böylece panel tuşu kapatılabilir.", "Ayarlar → Otomasyon bir yapay zekâ ajanını (Claude Code, Codex, Cursor, VS Code ve diğer programlar) bağlar: Hop hazır komutu ya da ayar bloğunu gösterir, ardından ajan zamanlayıcı kurabilir, görev ekleyebilir ve takipçiyi açabilir. Bir MCP sunucusu olan hopctl mcp ile çalışır.", "Takipçi: geçmişi CSV veya JSON olarak dışa aktarın.", "Ayarlarda ve el kitabında arama var, bir de komut paleti.", "Küçük düzeltmeler: raftaki adlar simgelerinin altına sığar, ajan köprüsü işlemciyi daha az yorar."]
        case .pl: text = ["Kreator pierwszego uruchomienia: „Pomiń” prowadzi do jednego ekranu podsumowania ze wszystkim, co jest włączone, a nowy krok skrótów ma ogólny przełącznik, więc klawisz panelu można wyłączyć.", "Ustawienia → Automatyzacja łączą agenta AI (Claude Code, Codex, Cursor, VS Code i inne programy): Hop pokazuje gotowe polecenie lub blok konfiguracji, a agent może potem ustawiać minutniki, dodawać zadania i włączać tracker. Działa przez hopctl mcp, serwer MCP.", "Tracker: historię można wyeksportować do CSV lub JSON.", "Ustawienia i podręcznik mają wyszukiwanie, jest też paleta poleceń.", "Drobiazgi: podpisy na półce mieszczą się pod ikonami, a most agentów mniej obciąża procesor."]
        case .sr: text = ["Чаробњак првог покретања: „Прескочи“ води на један екран са сажетком свега што је укључено, а нови корак пречица има главни прекидач, па се тастер панела може искључити.", "Подешавања → Аутоматизација повезује AI агента (Claude Code, Codex, Cursor, VS Code и друге програме): Hop приказује спремну команду или блок подешавања, а агент затим може да поставља тајмере, додаје задатке и укључује трекер. Ради преко hopctl mcp, MCP сервера.", "Трекер: историју можете извести као CSV или JSON.", "Подешавања и приручник имају претрагу, а ту је и палета команди.", "Ситнице: називи на полици стају испод иконица, а мост агената мање оптерећује процесор."]
        case .ar: text = ["معالج التشغيل الأول: «تخطي» يفتح شاشة ملخص واحدة بكل ما هو مفعّل، وخطوة الاختصارات الجديدة فيها مفتاح عام، فيمكن إيقاف مفتاح اللوحة.", "الإعدادات ← الأتمتة تربط وكيل ذكاء اصطناعي (Claude Code وCodex وCursor وVS Code وبرامج أخرى): يعرض Hop الأمر أو كتلة الإعدادات الجاهزة، ثم يستطيع الوكيل ضبط المؤقتات وإضافة المهام وتشغيل المتتبع. يعمل عبر hopctl mcp، وهو خادم MCP.", "المتتبع: صدّر سجلّك بصيغة CSV أو JSON.", "في الإعدادات والدليل بحث، وهناك أيضًا لوحة أوامر.", "تحسينات صغيرة: تتسع الأسماء على الرف تحت أيقوناتها، ويستهلك جسر الوكلاء معالجًا أقل."]
        case .he: text = ["אשף ההפעלה הראשונה: «דלג» מוביל למסך סיכום אחד עם כל מה שמופעל, ולשלב קיצורי המקשים החדש יש מתג כללי, כך שאפשר לכבות את מקש הלוח.", "הגדרות ← אוטומציה מחברות סוכן בינה מלאכותית (Claude Code, Codex, Cursor, VS Code ותוכנות אחרות): Hop מציג את הפקודה או בלוק ההגדרות המוכנים, ואז הסוכן יכול להפעיל טיימרים, להוסיף משימות ולהדליק את המעקב. זה פועל דרך hopctl mcp, שרת MCP.", "מעקב: אפשר לייצא את ההיסטוריה כ-CSV או JSON.", "בהגדרות ובמדריך יש חיפוש, ויש גם לוח פקודות.", "תיקונים קטנים: השמות על המדף נכנסים מתחת לסמלים, וגשר הסוכנים מעמיס פחות על המעבד."]
        case .fa: text = ["راهنمای اولین اجرا: «رد شدن» به یک صفحهٔ خلاصه با همهٔ موارد روشن می‌برد، و گام جدید میان‌برها یک کلید کلی دارد، پس می‌توان کلید پنل را خاموش کرد.", "تنظیمات ← خودکارسازی یک عامل هوش مصنوعی (Claude Code، Codex، Cursor، VS Code و برنامه‌های دیگر) را وصل می‌کند: Hop دستور یا بلوک تنظیمات آماده را نشان می‌دهد و عامل می‌تواند زمان‌سنج بگذارد، کار اضافه کند و ردیاب را روشن کند. این کار از طریق hopctl mcp، یک سرور MCP، انجام می‌شود.", "ردیاب: تاریخچه را به‌صورت CSV یا JSON خروجی بگیرید.", "تنظیمات و راهنما جست‌وجو دارند و یک پالت فرمان هم هست.", "بهبودهای کوچک: نام‌ها روی قفسه زیر نمادها جا می‌شوند و پل عامل‌ها پردازنده را کمتر مشغول می‌کند."]
        case .ur: text = ["پہلی بار چلانے کا وزرڈ: «چھوڑیں» ایک خلاصہ اسکرین پر لے جاتا ہے جس میں سب کچھ دکھتا ہے جو آن ہے، اور ہاٹ کیز کے نئے مرحلے میں ایک مرکزی سوئچ ہے، اس لیے پینل کی کلید بند کی جا سکتی ہے۔", "سیٹنگز ← آٹومیشن سے AI ایجنٹ (Claude Code، Codex، Cursor، VS Code اور دیگر پروگرام) جوڑا جا سکتا ہے: Hop تیار کمانڈ یا کنفیگ بلاک دکھاتا ہے، پھر ایجنٹ ٹائمر لگا سکتا ہے، کام شامل کر سکتا ہے اور ٹریکر آن کر سکتا ہے۔ یہ MCP سرور hopctl mcp کے ذریعے چلتا ہے۔", "ٹریکر: تاریخ کو CSV یا JSON میں برآمد کریں۔", "سیٹنگز اور ہینڈبک میں تلاش ہے، اور کمانڈ پیلیٹ بھی ہے۔", "چھوٹی بہتریاں: شیلف پر نام آئیکن کے نیچے سما جاتے ہیں، اور ایجنٹ برج پروسیسر پر کم بوجھ ڈالتا ہے۔"]
        }
        return text.map { patchNewsText($0, lang: lang) }
    }

    static func patch261Text(_ lang: AppLanguage) -> [String] {
        let text: [String]
        switch lang {
        case .en: text = ["Lid mode keeps the Mac awake even if another app turns sleep back on.", "The monitor shows how many CPU cores are busy, for example 8/10.", "Timer: when it ends, add 5 minutes from its notification. The tracker shows your streak of active days.", "Shift-click opens a clipboard entry, the shelf takes files and folders, and hidden modules come back to their old place. In screenshots, the blur settings bar always stays on screen."]
        case .ru: text = ["Режим крышки не даёт Mac уснуть, даже если другое приложение снова разрешает сон.", "Монитор показывает, сколько ядер процессора заняты, например 8/10.", "Таймер: когда он закончится, в уведомлении можно добавить 5 минут. Трекер показывает серию дней с работой.", "Shift-клик открывает запись буфера, на полку можно положить файлы и папки, а скрытый модуль возвращается на прежнее место. В снимках экрана полоса настроек размытия больше не уходит за край экрана."]
        case .de: text = ["Der Deckelmodus hält den Mac wach, auch wenn eine andere App den Ruhezustand wieder erlaubt.", "Der Monitor zeigt, wie viele CPU-Kerne ausgelastet sind, zum Beispiel 8/10.", "Timer: Nach Ablauf lassen sich in der Mitteilung 5 Minuten hinzufügen. Der Tracker zeigt deine Serie aktiver Tage.", "Shift-Klick öffnet einen Zwischenablage-Eintrag, das Regal nimmt Dateien und Ordner auf. Ausgeblendete Module kehren an ihren alten Platz zurück. Screenshots: Unschärfe-Leiste bleibt immer sichtbar."]
        case .es: text = ["El modo tapa mantiene el Mac despierto aunque otra app vuelva a permitir el reposo.", "El monitor muestra cuántos núcleos de CPU están ocupados, por ejemplo 8/10.", "Temporizador: al terminar, añade 5 minutos desde la notificación. El registro muestra tu racha de días activos.", "Shift-clic abre una entrada del portapapeles, el estante admite archivos y carpetas, y un módulo oculto vuelve a su sitio. En las capturas de pantalla, la barra de ajustes del desenfoque siempre permanece en pantalla."]
        case .pt: text = ["O modo tampa mantém o Mac acordado mesmo se outro app voltar a permitir o repouso.", "O monitor mostra quantos núcleos da CPU estão ocupados, por exemplo 8/10.", "Timer: ao terminar, adicione 5 minutos pela notificação. O rastreador mostra sua sequência de dias ativos.", "Shift-clique abre um item da área de transferência, a prateleira aceita arquivos e pastas, e um módulo oculto volta ao lugar de antes. Nas capturas de tela, a barra de ajustes do desfoque sempre fica na tela."]
        case .fr: text = ["Le mode capot garde le Mac éveillé même si une autre app réautorise la veille.", "Le moniteur indique combien de cœurs du processeur sont occupés, par exemple 8/10.", "Minuteur : à la fin, ajoutez 5 minutes depuis la notification. Le suivi affiche votre série de jours actifs.", "Maj-clic ouvre une entrée du presse-papiers, l'étagère accepte fichiers et dossiers, et un module masqué retrouve sa place. Dans les captures d'écran, la barre de réglages du flou reste toujours à l'écran."]
        case .it: text = ["La modalità coperchio tiene il Mac sveglio anche se un'altra app riattiva lo stop.", "Il monitor mostra quanti core della CPU sono occupati, per esempio 8/10.", "Timer: alla fine, aggiungi 5 minuti dalla notifica. Il tracker mostra la tua serie di giorni attivi.", "Maiusc-clic apre una voce degli appunti, lo scaffale accetta file e cartelle e un modulo nascosto torna al suo posto. Negli screenshot, la barra delle impostazioni della sfocatura resta sempre sullo schermo."]
        case .zh: text = ["即使其他应用重新允许睡眠，合盖模式也会让 Mac 保持唤醒。", "监控会显示有多少个 CPU 核心正忙，例如 8/10。", "计时器：结束时可在通知中再加 5 分钟。追踪器会显示你连续活跃的天数。", "Shift-点按可打开剪贴板条目，架子可以放文件和文件夹，隐藏的模块会回到原来的位置。 截屏时，模糊设置栏始终保持在屏幕内。"]
        case .ja: text = ["ほかのアプリがスリープを再び許可しても、ふたモードは Mac を起こしたままにします。", "モニターに、使用中の CPU コア数が表示されます（例: 8/10）。", "タイマー: 終了時は通知から 5 分追加できます。トラッカーには連続して作業した日数が表示されます。", "Shift-クリックでクリップボードの項目を開けます。棚にはファイルとフォルダも置け、非表示にしたモジュールは元の場所に戻ります。 スクリーンショットでは、ぼかし設定バーが常に画面内に収まります。"]
        case .nl: text = ["De klepmodus houdt de Mac wakker, ook als een andere app de sluimerstand weer toestaat.", "De monitor toont hoeveel CPU-kernen bezig zijn, bijvoorbeeld 8/10.", "Timer: voeg na afloop 5 minuten toe vanuit de melding. De tracker toont je reeks actieve dagen.", "Shift-klik opent een item van het klembord, de plank neemt bestanden en mappen op, en een verborgen module keert terug naar zijn oude plek. In schermafbeeldingen blijft de instellingenbalk voor de vervaging altijd op het scherm."]
        case .ko: text = ["다른 앱이 잠자기를 다시 허용해도 덮개 모드가 Mac을 깨어 있게 유지합니다.", "모니터에 사용 중인 CPU 코어 수가 표시됩니다(예: 8/10).", "타이머: 끝나면 알림에서 5분을 더할 수 있습니다. 트래커에 연속으로 활동한 일수가 표시됩니다.", "Shift-클릭으로 클립보드 항목을 열고, 선반에 파일과 폴더도 둘 수 있으며, 숨긴 모듈은 원래 자리로 돌아옵니다. 스크린샷에서 흐림 설정 막대가 항상 화면 안에 유지됩니다."]
        case .th: text = ["โหมดฝาพับยังคงให้ Mac ทำงานอยู่ แม้แอปอื่นจะอนุญาตให้พักเครื่องอีกครั้ง", "หน้าจอตรวจสอบแสดงจำนวนคอร์ CPU ที่กำลังทำงาน เช่น 8/10", "ตัวจับเวลา: เพิ่ม 5 นาทีจากการแจ้งเตือนได้เมื่อหมดเวลา ตัวติดตามแสดงจำนวนวันที่ทำงานต่อเนื่อง", "Shift-คลิกเปิดรายการในคลิปบอร์ด ชั้นวางรับไฟล์และโฟลเดอร์ได้ และโมดูลที่ซ่อนไว้จะกลับไปที่เดิม ในภาพหน้าจอ แถบตั้งค่าการเบลอจะอยู่ในหน้าจอเสมอ"]
        case .vi: text = ["Chế độ gập nắp giữ Mac luôn thức, kể cả khi ứng dụng khác cho phép ngủ trở lại.", "Màn hình giám sát cho biết bao nhiêu nhân CPU đang bận, ví dụ 8/10.", "Hẹn giờ: khi hết giờ có thể thêm 5 phút từ thông báo. Trình theo dõi hiển thị chuỗi ngày bạn làm việc.", "Shift-nhấp mở một mục trong bộ nhớ tạm, kệ nhận cả tệp và thư mục, và mô-đun đã ẩn trở về chỗ cũ. Trong ảnh chụp màn hình, thanh cài đặt làm mờ luôn nằm trong màn hình."]
        case .hi: text = ["कोई दूसरा ऐप स्लीप फिर से चालू कर दे, तब भी लिड मोड Mac को जगाए रखता है।", "मॉनिटर दिखाता है कि CPU के कितने कोर व्यस्त हैं, जैसे 8/10।", "टाइमर: खत्म होने पर सूचना से 5 मिनट जोड़ें। ट्रैकर लगातार सक्रिय दिनों का सिलसिला दिखाता है।", "Shift-क्लिक क्लिपबोर्ड की प्रविष्टि खोलता है, शेल्फ पर फ़ाइलें और फ़ोल्डर रखे जा सकते हैं, और छिपाया गया मॉड्यूल अपनी पुरानी जगह लौटता है। स्क्रीनशॉट में धुंधलापन की सेटिंग वाली पट्टी हमेशा स्क्रीन पर बनी रहती है।"]
        case .id: text = ["Mode tutup menjaga Mac tetap aktif meski aplikasi lain mengizinkan tidur lagi.", "Monitor menampilkan berapa inti CPU yang sibuk, misalnya 8/10.", "Timer: saat selesai, tambahkan 5 menit dari notifikasi. Pelacak menampilkan rentetan hari aktif Anda.", "Shift-klik membuka entri papan klip, rak menerima file dan folder, dan modul yang disembunyikan kembali ke tempat semula. Di tangkapan layar, bilah pengaturan blur selalu tetap berada di layar."]
        case .tr: text = ["Başka bir uygulama uykuya yeniden izin verse bile kapak modu Mac'i uyanık tutar.", "Monitör, kaç CPU çekirdeğinin meşgul olduğunu gösterir, örneğin 8/10.", "Zamanlayıcı: bittiğinde bildirimden 5 dakika ekleyin. Takipçi aktif günlerden oluşan serinizi gösterir.", "Shift-tık pano kaydını açar, raf dosya ve klasörleri de alır, gizlenen modül eski yerine döner. Ekran görüntülerinde bulanıklık ayarları çubuğu her zaman ekranda kalır."]
        case .pl: text = ["Tryb klapy nie pozwala Macowi zasnąć, nawet gdy inna aplikacja znów zezwoli na uśpienie.", "Monitor pokazuje, ile rdzeni procesora jest zajętych, na przykład 8/10.", "Minutnik: po zakończeniu dodaj 5 minut z powiadomienia. Tracker pokazuje twoją serię aktywnych dni.", "Shift-klik otwiera wpis ze schowka, półka przyjmuje pliki i foldery, a ukryty moduł wraca na swoje miejsce. Na zrzutach ekranu pasek ustawień rozmycia zawsze pozostaje na ekranie."]
        case .ar: text = ["يُبقي وضع الغطاء جهاز Mac مستيقظًا حتى لو سمح تطبيق آخر بالسكون مجددًا.", "تعرض المراقبة عدد أنوية المعالج المشغولة، مثل 8/10.", "المؤقت: أضف 5 دقائق من الإشعار عند انتهائه. يعرض المتتبع سلسلة أيامك النشطة.", "النقر مع Shift يفتح عنصر الحافظة، ويقبل الرف الملفات والمجلدات، وتعود الوحدة المخفية إلى مكانها السابق. في لقطات الشاشة، يبقى شريط إعدادات التمويه دائمًا ضمن الشاشة."]
        case .he: text = ["מצב המכסה משאיר את ה-Mac ער גם אם אפליקציה אחרת מאפשרת שוב שינה.", "המוניטור מציג כמה ליבות מעבד עסוקות, למשל 8/10.", "טיימר: כשהוא מסתיים, הוסיפו 5 דקות מההתראה. המעקב מציג את רצף הימים הפעילים שלכם.", "לחיצה עם Shift פותחת פריט מהלוח, המדף מקבל קבצים ותיקיות, ומודול מוסתר חוזר למקומו הקודם. בצילומי מסך, סרגל הגדרות הטשטוש תמיד נשאר על המסך."]
        case .fa: text = ["حالت درِ دستگاه Mac را بیدار نگه می‌دارد، حتی اگر برنامهٔ دیگری دوباره اجازهٔ خواب بدهد.", "پایشگر نشان می‌دهد چند هستهٔ پردازنده مشغول‌اند، مثلاً 8/10.", "زمان‌سنج: وقتی تمام شد، از اعلان ۵ دقیقه اضافه کنید. ردیاب زنجیرهٔ روزهای فعال شما را نشان می‌دهد.", "کلیک با Shift یک مورد کلیپ‌بورد را باز می‌کند، قفسه فایل و پوشه هم می‌پذیرد و ماژول پنهان‌شده به جای قبلی‌اش برمی‌گردد. در اسکرین‌شات‌ها، نوار تنظیمات محو همیشه روی صفحه می‌ماند."]
        case .ur: text = ["کوئی دوسری ایپ دوبارہ سلیپ کی اجازت دے دے، تب بھی ڈھکن موڈ Mac کو جاگتا رکھتا ہے۔", "مانیٹر دکھاتا ہے کہ CPU کے کتنے کور مصروف ہیں، مثلاً 8/10۔", "ٹائمر: ختم ہونے پر اطلاع سے 5 منٹ بڑھائیں۔ ٹریکر فعال دنوں کا سلسلہ دکھاتا ہے۔", "کلپ بورڈ کی اندراج Shift-کلک سے کھلتی ہے، شیلف فائلیں اور فولڈر بھی لیتی ہے، اور چھپایا گیا ماڈیول اپنی پرانی جگہ لوٹ آتا ہے۔ اسکرین شاٹس میں دھندلاہٹ کی سیٹنگز کی پٹی ہمیشہ اسکرین پر رہتی ہے۔"]
        case .sr: text = ["Режим поклопца држи Mac будним чак и ако друга апликација поново дозволи спавање.", "Монитор показује колико језгара процесора је заузето, на пример 8/10.", "Тајмер: када истекне, додајте 5 минута из обавештења. Трекер приказује ваш низ активних дана.", "Shift-клик отвара ставку из оставе, полица прима датотеке и фасцикле, а сакривени модул се враћа на старо место. На снимцима екрана трака са подешавањима замућења увек остаје на екрану."]
        }
        return text.map { patchNewsText($0, lang: lang) }
    }

    static func patch2510Text(_ lang: AppLanguage) -> [String] {
        let text: [String]
        switch lang {
        case .en: text = ["Lid mode stays on when you open the lid again, however long it was closed."]
        case .ru: text = ["Режим крышки остаётся включённым, когда вы снова открываете крышку, сколько бы она ни была закрыта."]
        case .de: text = ["Der Deckelmodus bleibt an, wenn du den Deckel wieder öffnest, egal wie lange er zu war."]
        case .es: text = ["El modo tapa sigue activo al volver a abrir la tapa, sin importar cuánto tiempo estuvo cerrada."]
        case .pt: text = ["O modo tampa continua ligado quando você abre a tampa de novo, não importa quanto tempo ela ficou fechada."]
        case .fr: text = ["Le mode capot reste actif quand vous rouvrez le capot, quelle que soit la durée de fermeture."]
        case .it: text = ["La modalità coperchio resta attiva quando riapri il coperchio, per quanto a lungo sia rimasto chiuso."]
        case .zh: text = ["无论合盖多久，再次打开时合盖模式仍保持开启。"]
        case .ja: text = ["ふたをどれだけ長く閉じていても、開けたときにふたモードはオンのままです。"]
        case .nl: text = ["De klepmodus blijft aan als je de klep weer opent, hoe lang hij ook dicht was."]
        case .ko: text = ["덮개를 얼마나 오래 닫아 두었든 다시 열어도 덮개 모드가 유지됩니다."]
        case .th: text = ["โหมดฝาพับยังเปิดอยู่เมื่อคุณเปิดฝาอีกครั้ง ไม่ว่าจะปิดไว้นานเท่าใด"]
        case .vi: text = ["Chế độ gập nắp vẫn bật khi bạn mở nắp lại, dù nắp đã đóng bao lâu."]
        case .hi: text = ["ढक्कन कितनी भी देर बंद रहा हो, उसे फिर खोलने पर लिड मोड चालू रहता है।"]
        case .id: text = ["Mode tutup tetap aktif saat Anda membuka tutup lagi, berapa pun lamanya tertutup."]
        case .tr: text = ["Kapak ne kadar uzun süre kapalı kalmış olursa olsun, yeniden açtığınızda kapak modu açık kalır."]
        case .pl: text = ["Tryb klapy pozostaje włączony po ponownym otwarciu klapy, niezależnie od tego, jak długo była zamknięta."]
        case .ar: text = ["يبقى وضع الغطاء مفعّلًا عند فتح الغطاء مجددًا، مهما طالت مدة إغلاقه."]
        case .he: text = ["מצב המכסה נשאר פעיל כשפותחים שוב את המכסה, לא משנה כמה זמן היה סגור."]
        case .fa: text = ["حالت درِ دستگاه هنگام باز کردن دوباره‌ی در روشن می‌ماند، هر قدر هم بسته مانده باشد."]
        case .ur: text = ["ڈھکن کتنی ہی دیر بند رہا ہو، اسے دوبارہ کھولنے پر ڈھکن موڈ چلتا رہتا ہے۔"]
        case .sr: text = ["Режим поклопца остаје укључен када поново отвориш поклопац, без обзира колико је дуго био затворен."]
        }
        return text.map { patchNewsText($0, lang: lang) }
    }

    static func patch259Text(_ lang: AppLanguage) -> [String] {
        let text: [String]
        switch lang {
        case .en: text = ["Lid mode stays on until you turn it off, its time runs out, or the Mac sleeps or shuts down.", "The torrent removal menu fits on one line. The cooling notice appears only after a manual fan mode ends."]
        case .ru: text = ["Режим крышки работает, пока вы его не выключите, не истечёт его время или Mac не уснёт или не выключится.", "Меню удаления торрента помещается в одну строку. Уведомление об охлаждении появляется только после ручного режима вентиляторов."]
        case .de: text = ["Der Deckelmodus bleibt an, bis du ihn ausschaltest, seine Zeit abläuft oder der Mac schläft oder sich abschaltet.", "Das Menü zum Entfernen eines Torrents passt in eine Zeile. Der Kühlhinweis erscheint nur nach einem manuellen Lüftermodus."]
        case .es: text = ["El modo tapa sigue activo hasta que lo apagues, se acabe su tiempo o el Mac entre en reposo o se apague.", "El menú para quitar un torrent cabe en una línea. El aviso de refrigeración solo aparece al terminar un modo manual de ventiladores."]
        case .pt: text = ["O modo tampa fica ligado até você desligá-lo, o tempo acabar ou o Mac entrar em repouso ou desligar.", "O menu para remover um torrent cabe numa linha. O aviso de refrigeração só aparece depois de um modo manual das ventoinhas."]
        case .fr: text = ["Le mode capot reste actif jusqu'à ce que vous le coupiez, que son délai expire ou que le Mac se mette en veille ou s'éteigne.", "Le menu de suppression d'un torrent tient sur une ligne. L'alerte refroidissement n'apparaît qu'à la fin d'un mode ventilateur manuel."]
        case .it: text = ["La modalità coperchio resta attiva finché non la spegni, scade il suo tempo o il Mac va in stop o si spegne.", "Il menu per rimuovere un torrent sta su una riga. L'avviso di raffreddamento compare solo dopo una modalità manuale delle ventole."]
        case .zh: text = ["合盖模式会一直开启，直到你将其关闭、时间结束，或 Mac 睡眠或关机。", "删除种子的菜单只占一行。散热提示只在手动风扇模式结束后出现。"]
        case .ja: text = ["ふたモードは、オフにするか時間が切れるか、Mac がスリープまたはシステム終了するまで続きます。", "トレントの削除メニューは 1 行に収まります。冷却の通知は手動ファンモードの終了後にだけ表示されます。"]
        case .nl: text = ["De klepmodus blijft aan tot je hem uitzet, de tijd om is of de Mac slaapt of uitschakelt.", "Het menu om een torrent te verwijderen past op één regel. De koelmelding verschijnt alleen na een handmatige ventilatormodus."]
        case .ko: text = ["덮개 모드는 직접 끄거나 시간이 끝나거나 Mac이 잠자기 또는 종료될 때까지 유지됩니다.", "토렌트 삭제 메뉴가 한 줄에 들어갑니다. 냉각 알림은 수동 팬 모드가 끝난 뒤에만 나타납니다."]
        case .th: text = ["โหมดฝาพับเปิดอยู่จนกว่าคุณจะปิด หมดเวลา หรือ Mac เข้าสู่โหมดพักหรือปิดเครื่อง", "เมนูลบทอร์เรนต์อยู่ในบรรทัดเดียว การแจ้งเตือนการระบายความร้อนแสดงเฉพาะหลังโหมดพัดลมแบบกำหนดเองจบลง"]
        case .vi: text = ["Chế độ gập nắp vẫn bật cho đến khi bạn tắt, hết thời gian, hoặc Mac ngủ hay tắt máy.", "Menu xóa torrent nằm gọn trên một dòng. Thông báo làm mát chỉ hiện sau khi chế độ quạt thủ công kết thúc."]
        case .hi: text = ["लिड मोड तब तक चालू रहता है जब तक आप इसे बंद न करें, इसका समय खत्म न हो, या Mac स्लीप या बंद न हो।", "टोरेंट हटाने का मेनू एक पंक्ति में आ जाता है। कूलिंग सूचना केवल मैनुअल फ़ैन मोड खत्म होने के बाद दिखती है।"]
        case .id: text = ["Mode tutup tetap aktif sampai Anda mematikannya, waktunya habis, atau Mac tidur atau dimatikan.", "Menu hapus torrent muat dalam satu baris. Pemberitahuan pendinginan hanya muncul setelah mode kipas manual berakhir."]
        case .tr: text = ["Kapak modu siz kapatana, süresi dolana ya da Mac uyuyana veya kapanana kadar açık kalır.", "Torrent kaldırma menüsü tek satıra sığar. Soğutma bildirimi yalnızca elle seçilen fan modu bittikten sonra görünür."]
        case .pl: text = ["Tryb klapy działa, dopóki go nie wyłączysz, nie minie jego czas albo Mac nie uśpi się lub nie wyłączy.", "Menu usuwania torrenta mieści się w jednym wierszu. Powiadomienie o chłodzeniu pojawia się tylko po ręcznym trybie wentylatorów."]
        case .ar: text = ["يبقى وضع الغطاء مفعّلًا حتى توقفه أو ينتهي وقته أو يدخل Mac في السكون أو يُطفأ.", "تتسع قائمة إزالة التورنت في سطر واحد. يظهر إشعار التبريد فقط بعد انتهاء وضع المراوح اليدوي."]
        case .he: text = ["מצב המכסה נשאר פעיל עד שתכבה אותו, הזמן שלו יסתיים או ה-Mac ייכנס למצב שינה או ייכבה.", "תפריט הסרת הטורנט נכנס בשורה אחת. הודעת הקירור מופיעה רק אחרי שמצב מאוורר ידני מסתיים."]
        case .fa: text = ["حالت درِ دستگاه روشن می‌ماند تا وقتی آن را خاموش کنید، زمانش تمام شود یا Mac به خواب برود یا خاموش شود.", "منوی حذف تورنت در یک خط جا می‌شود. اعلان خنک‌سازی فقط پس از پایان حالت دستی فن نمایش داده می‌شود."]
        case .ur: text = ["ڈھکن موڈ تب تک چلتا ہے جب تک آپ اسے بند نہ کریں، اس کا وقت ختم نہ ہو، یا Mac سلیپ یا بند نہ ہو۔", "ٹورنٹ ہٹانے کا مینو ایک سطر میں آ جاتا ہے۔ کولنگ کی اطلاع صرف دستی پنکھا موڈ ختم ہونے کے بعد دکھائی دیتی ہے۔"]
        case .sr: text = ["Режим поклопца остаје укључен док га не искључиш, док му не истекне време или док Mac не заспи или се не угаси.", "Мени за уклањање торента стаје у један ред. Обавештење о хлађењу се појављује само после ручног режима вентилатора."]
        }
        return text.map { patchNewsText($0, lang: lang) }
    }

    static func patch258Text(_ lang: AppLanguage) -> [String] {
        let text: [String]
        switch lang {
        case .en: text = ["Commands from AI agents always reach Hop, even when a test build of Hop is installed next to it."]
        case .ru: text = ["Команды от ИИ-агентов всегда доходят до Hop, даже если рядом установлена тестовая сборка Hop."]
        case .de: text = ["Befehle von KI-Agenten erreichen immer Hop, auch wenn daneben eine Testversion von Hop installiert ist."]
        case .es: text = ["Las órdenes de los agentes de IA siempre llegan a Hop, aunque haya una versión de prueba de Hop instalada al lado."]
        case .pt: text = ["Os comandos dos agentes de IA chegam sempre ao Hop, mesmo com uma versão de teste do Hop instalada ao lado."]
        case .fr: text = ["Les commandes des agents IA arrivent toujours à Hop, même si une version de test de Hop est installée à côté."]
        case .it: text = ["I comandi degli agenti IA arrivano sempre a Hop, anche se accanto è installata una versione di prova di Hop."]
        case .zh: text = ["即使旁边安装了 Hop 测试版，AI 代理发出的命令也始终送达 Hop。"]
        case .ja: text = ["Hop のテスト版が一緒にインストールされていても、AI エージェントのコマンドは必ず Hop に届きます。"]
        case .nl: text = ["Opdrachten van AI-agents komen altijd bij Hop aan, ook als er een testversie van Hop naast staat."]
        case .ko: text = ["Hop 테스트 빌드가 함께 설치되어 있어도 AI 에이전트의 명령은 항상 Hop으로 전달됩니다."]
        case .th: text = ["คำสั่งจากเอเจนต์ AI ส่งถึง Hop เสมอ แม้จะติดตั้ง Hop รุ่นทดสอบไว้ด้วย"]
        case .vi: text = ["Lệnh từ tác nhân AI luôn đến đúng Hop, kể cả khi bản thử nghiệm của Hop được cài bên cạnh."]
        case .hi: text = ["Hop का टेस्ट बिल्ड साथ में इंस्टॉल होने पर भी AI एजेंट के कमांड हमेशा Hop तक पहुँचते हैं।"]
        case .id: text = ["Perintah dari agen AI selalu sampai ke Hop, meski versi uji Hop terpasang di sampingnya."]
        case .tr: text = ["Yanında Hop'un bir test sürümü kurulu olsa bile yapay zekâ ajanlarının komutları her zaman Hop'a ulaşır."]
        case .pl: text = ["Polecenia od agentów AI zawsze trafiają do Hop, nawet gdy obok jest zainstalowana testowa wersja Hop."]
        case .ar: text = ["تصل أوامر وكلاء الذكاء الاصطناعي دائمًا إلى Hop، حتى عند تثبيت نسخة تجريبية من Hop بجانبه."]
        case .he: text = ["פקודות מסוכני AI תמיד מגיעות ל-Hop, גם כשגרסת ניסיון של Hop מותקנת לצדו."]
        case .fa: text = ["فرمان‌های عامل‌های هوش مصنوعی همیشه به Hop می‌رسند، حتی وقتی نسخهٔ آزمایشی Hop کنار آن نصب است."]
        case .ur: text = ["ساتھ میں Hop کا آزمائشی ورژن انسٹال ہو تب بھی AI ایجنٹس کے کمانڈ ہمیشہ Hop تک پہنچتے ہیں۔"]
        case .sr: text = ["Команде AI агената увек стижу до Hop-а, чак и када је поред њега инсталирана пробна верзија Hop-а."]
        }
        return text.map { patchNewsText($0, lang: lang) }
    }

    static func patch257Text(_ lang: AppLanguage) -> [String] {
        let text: [String]
        switch lang {
        case .en: text = ["With the lid closed and the screen off, Awake and the lid switch no longer turn off after 90 seconds. If a safeguard turns the lid switch off, Awake keeps running."]
        case .ru: text = ["При закрытой крышке и погасшем экране Awake и кнопка крышки больше не выключаются через полторы минуты. Если защита выключает кнопку крышки, Awake продолжает работать."]
        case .de: text = ["Bei zugeklapptem Deckel und dunklem Bildschirm gehen Awake und Deckelmodus nicht mehr nach etwa anderthalb Minuten aus. Schaltet ein Schutz den Deckelmodus ab, läuft Awake weiter."]
        case .es: text = ["Con la tapa cerrada y la pantalla apagada, Awake y el botón de la tapa ya no se apagan al cabo de un minuto y medio. Si una protección apaga el botón de la tapa, Awake sigue funcionando."]
        case .pt: text = ["Com a tampa fechada e o ecrã apagado, o Awake e o botão da tampa já não se desligam ao fim de um minuto e meio. Se uma proteção desligar o botão da tampa, o Awake continua a funcionar."]
        case .fr: text = ["Capot fermé et écran éteint, Awake et le bouton du capot ne s’arrêtent plus au bout d’une minute et demie. Si une protection désactive le bouton du capot, Awake continue."]
        case .it: text = ["Con il coperchio chiuso e lo schermo spento, Awake e il pulsante del coperchio non si spengono più dopo circa un minuto e mezzo. Se una protezione spegne il pulsante del coperchio, Awake continua a funzionare."]
        case .zh: text = ["合上盖子、屏幕熄灭后，Awake 和合盖开关不再在约一分半钟后自动关闭。安全保护关闭合盖开关时，Awake 继续运行。"]
        case .ja: text = ["ふたを閉じて画面が消えても、Awake とふたのスイッチが約1分半でオフになることはなくなりました。保護機能がふたのスイッチをオフにしても、Awake は動き続けます。"]
        case .nl: text = ["Met het deksel dicht en het scherm uit gaan Awake en de dekselschakelaar niet meer na ongeveer anderhalve minuut uit. Zet een beveiliging de dekselschakelaar uit, dan blijft Awake draaien."]
        case .ko: text = ["덮개를 닫고 화면이 꺼져도 Awake와 덮개 스위치가 약 1분 30초 뒤에 꺼지지 않습니다. 보호 기능이 덮개 스위치를 꺼도 Awake는 계속 작동합니다."]
        case .th: text = ["เมื่อปิดฝาและหน้าจอดับ Awake และสวิตช์ฝาเครื่องจะไม่ปิดเองหลังผ่านไปราวหนึ่งนาทีครึ่งอีกต่อไป เมื่อระบบป้องกันปิดสวิตช์ฝาเครื่อง Awake ยังทำงานต่อ"]
        case .vi: text = ["Khi gập nắp và màn hình tắt, Awake và nút nắp máy không còn tự tắt sau khoảng một phút rưỡi. Khi cơ chế bảo vệ tắt nút nắp máy, Awake vẫn tiếp tục chạy."]
        case .hi: text = ["ढक्कन बंद और स्क्रीन बंद होने पर Awake और ढक्कन का स्विच अब लगभग डेढ़ मिनट बाद बंद नहीं होते। सुरक्षा व्यवस्था ढक्कन का स्विच बंद करे, तब भी Awake चलता रहता है।"]
        case .id: text = ["Saat tutup ditutup dan layar mati, Awake dan sakelar tutup tidak lagi mati setelah sekitar satu setengah menit. Jika pengaman mematikan sakelar tutup, Awake tetap berjalan."]
        case .tr: text = ["Kapak kapalı ve ekran kararmışken Awake ve kapak düğmesi artık yaklaşık bir buçuk dakika sonra kapanmaz. Bir güvenlik önlemi kapak düğmesini kapatırsa Awake çalışmaya devam eder."]
        case .pl: text = ["Przy zamkniętej pokrywie i wygaszonym ekranie Awake i przełącznik pokrywy nie wyłączają się już po około półtorej minuty. Gdy zabezpieczenie wyłączy przełącznik pokrywy, Awake działa dalej."]
        case .ar: text = ["مع إغلاق الغطاء وإطفاء الشاشة، لم يعد Awake ومفتاح الغطاء يتوقفان بعد نحو دقيقة ونصف. وإذا أوقفت الحماية مفتاح الغطاء، يواصل Awake العمل."]
        case .he: text = ["כשהמכסה סגור והמסך כבוי, Awake ומתג המכסה כבר לא נכבים אחרי כדקה וחצי. כשהגנה מכבה את מתג המכסה, Awake ממשיך לפעול."]
        case .fa: text = ["با درِ بسته و صفحهٔ خاموش، Awake و کلید درِ دستگاه دیگر پس از حدود یک دقیقه و نیم خاموش نمی‌شوند. اگر محافظ، کلید در را خاموش کند، Awake به کار ادامه می‌دهد."]
        case .ur: text = ["ڈھکن بند اور اسکرین بند ہونے پر Awake اور ڈھکن کا سوئچ اب تقریباً ڈیڑھ منٹ بعد بند نہیں ہوتے۔ حفاظتی نظام ڈھکن کا سوئچ بند کرے تو بھی Awake چلتا رہتا ہے۔"]
        case .sr: text = ["Са затвореним поклопцем и угашеним екраном, Awake и прекидач поклопца се више не искључују после око минут и по. Када заштита искључи прекидач поклопца, Awake наставља да ради."]
        }
        return text.map { patchNewsText($0, lang: lang) }
    }

    static func patch256Text(_ lang: AppLanguage) -> [String] {
        let text: [String]
        switch lang {
        case .en: text = ["Starting the audio mixer and stopping Hop Mix no longer pause Hop. The mixer shows that it is starting from the click."]
        case .ru: text = ["Запуск аудиомикшера и остановка Hop Mix больше не подвешивают Hop. Микшер показывает запуск сразу по клику."]
        case .de: text = ["Den Audiomixer starten und Hop Mix stoppen hält Hop nicht mehr an. Der Mixer zeigt den Start ab dem Klick."]
        case .es: text = ["Iniciar el mezclador de audio y detener Hop Mix ya no detiene Hop. El mezclador muestra el arranque desde el clic."]
        case .pt: text = ["Iniciar o misturador de áudio e parar o Hop Mix já não param o Hop. O misturador mostra o arranque desde o clique."]
        case .fr: text = ["Lancer le mixeur audio et arrêter Hop Mix ne figent plus Hop. Le mixeur affiche son démarrage dès le clic."]
        case .it: text = ["Avviare il mixer audio e fermare Hop Mix non bloccano più Hop. Il mixer mostra l’avvio dal clic."]
        case .zh: text = ["启动音频混音器和停止 Hop Mix 不再让 Hop 卡住。点击后混音器会立即显示正在启动。"]
        case .ja: text = ["オーディオミキサーの起動と Hop Mix の停止で Hop が止まらなくなりました。ミキサーはクリック直後から起動中を表示します。"]
        case .nl: text = ["De audiomixer starten en Hop Mix stoppen houden Hop niet meer op. De mixer toont het starten vanaf de klik."]
        case .ko: text = ["오디오 믹서를 시작하거나 Hop Mix를 중지해도 Hop이 멈추지 않습니다. 믹서는 클릭하는 즉시 시작 중임을 표시합니다."]
        case .th: text = ["การเริ่มมิกเซอร์เสียงและการหยุด Hop Mix ไม่ทำให้ Hop ค้างอีกต่อไป มิกเซอร์แสดงสถานะกำลังเริ่มทันทีที่คลิก"]
        case .vi: text = ["Khởi động bộ trộn âm thanh và dừng Hop Mix không còn làm Hop bị đứng. Bộ trộn hiển thị trạng thái đang khởi động ngay khi bấm."]
        case .hi: text = ["ऑडियो मिक्सर शुरू करने और Hop Mix रोकने पर Hop अब नहीं रुकता। मिक्सर क्लिक करते ही शुरू होना दिखाता है।"]
        case .id: text = ["Memulai mixer audio dan menghentikan Hop Mix tidak lagi menahan Hop. Mixer menunjukkan proses mulai sejak diklik."]
        case .tr: text = ["Ses mikserini başlatmak ve Hop Mix’i durdurmak artık Hop’u durdurmaz. Mikser tıklar tıklamaz başladığını gösterir."]
        case .pl: text = ["Uruchamianie miksera dźwięku i zatrzymywanie Hop Mix nie wstrzymują już Hop. Mikser pokazuje start od razu po kliknięciu."]
        case .ar: text = ["لم يعد تشغيل خلاط الصوت وإيقاف Hop Mix يوقفان Hop. ويعرض الخلاط بدء التشغيل فور النقر."]
        case .he: text = ["הפעלת מערבל השמע ועצירת Hop Mix כבר לא עוצרות את Hop. המערבל מציג את ההפעלה מיד עם הלחיצה."]
        case .fa: text = ["راه‌اندازی میکسر صدا و توقف Hop Mix دیگر Hop را متوقف نمی‌کنند. میکسر از لحظهٔ کلیک، شروع را نشان می‌دهد."]
        case .ur: text = ["آڈیو مکسر شروع کرنے اور Hop Mix روکنے سے اب Hop نہیں رکتا۔ مکسر کلک کرتے ہی شروع ہونا دکھاتا ہے۔"]
        case .sr: text = ["Покретање аудио миксера и заустављање Hop Mix-а више не заустављају Hop. Миксер приказује покретање од самог клика."]
        }
        return text.map { patchNewsText($0, lang: lang) }
    }

    static func patch255Text(_ lang: AppLanguage) -> [String] {
        let text: [String]
        switch lang {
        case .en: text = ["Controls respond on click: the closed-lid button, cooling modes, VPN, the network filter, keyboard lock, launch at login and stopping the speed test. A refused change turns back with its reason.", "Removing apps, emptying the Trash, installing an update and snapping windows no longer pause Hop."]
        case .ru: text = ["Кнопки отзываются сразу по клику: закрытая крышка, режимы охлаждения, VPN, сетевой фильтр, блокировка клавиатуры, запуск при входе и остановка теста скорости. Если система отказала, кнопка возвращается и показывает причину.", "Удаление программ, очистка корзины, установка обновления и раскладка окон больше не подвешивают Hop."]
        case .de: text = ["Bedienelemente reagieren beim Klick: Deckeltaste, Kühlmodi, VPN, Netzwerkfilter, Tastatursperre, Start bei Anmeldung und das Stoppen des Speedtests. Eine abgelehnte Änderung springt mit ihrem Grund zurück.", "Apps entfernen, den Papierkorb leeren, ein Update installieren und Fenster anordnen halten Hop nicht mehr an."]
        case .es: text = ["Los controles responden al hacer clic: el botón de tapa cerrada, los modos de refrigeración, la VPN, el filtro de red, el bloqueo del teclado, el inicio al iniciar sesión y la parada del test de velocidad. Un cambio rechazado vuelve atrás con su motivo.", "Desinstalar apps, vaciar la papelera, instalar una actualización y colocar ventanas ya no detienen Hop."]
        case .pt: text = ["Os controlos respondem ao clique: o botão de tampa fechada, os modos de arrefecimento, a VPN, o filtro de rede, o bloqueio do teclado, o arranque ao iniciar sessão e a paragem do teste de velocidade. Uma alteração recusada volta atrás com o motivo.", "Remover apps, esvaziar o lixo, instalar uma atualização e organizar janelas já não param o Hop."]
        case .fr: text = ["Les commandes réagissent au clic : bouton capot fermé, refroidissement, VPN, filtre réseau, verrouillage du clavier, ouverture à la connexion et arrêt du test de débit. Un changement refusé revient en arrière avec sa raison.", "Supprimer des apps, vider la corbeille, installer une mise à jour et disposer les fenêtres ne figent plus Hop."]
        case .it: text = ["I comandi rispondono al clic: pulsante del coperchio chiuso, modalità di raffreddamento, VPN, filtro di rete, blocco della tastiera, avvio all’accesso e arresto del test di velocità. Una modifica rifiutata torna indietro con il motivo.", "Rimuovere app, svuotare il cestino, installare un aggiornamento e disporre le finestre non bloccano più Hop."]
        case .zh: text = ["控件点击即响应：合盖按钮、散热模式、VPN、网络过滤、键盘锁定、登录时启动以及停止网速测试。被拒绝的更改会恢复原状并显示原因。", "卸载应用、清倒废纸篓、安装更新和排列窗口不再让 Hop 卡住。"]
        case .ja: text = ["操作がクリックですぐ反映されます：ふたを閉じたモードのボタン、冷却モード、VPN、ネットワークフィルタ、キーボードロック、ログイン時の起動、速度テストの停止。拒否された変更は理由とともに元に戻ります。", "アプリの削除、ゴミ箱を空にする操作、アップデートのインストール、ウインドウの配置で Hop が止まらなくなりました。"]
        case .nl: text = ["Bediening reageert bij de klik: de knop voor gesloten deksel, koelmodi, VPN, het netwerkfilter, toetsenbordvergrendeling, starten bij inloggen en het stoppen van de snelheidstest. Een geweigerde wijziging springt terug met de reden.", "Apps verwijderen, de prullenmand legen, een update installeren en vensters schikken houden Hop niet meer op."]
        case .ko: text = ["컨트롤이 클릭하는 즉시 반응합니다: 덮개 닫힘 버튼, 냉각 모드, VPN, 네트워크 필터, 키보드 잠금, 로그인 시 실행, 속도 테스트 중지. 거부된 변경은 이유와 함께 되돌아갑니다.", "앱 제거, 휴지통 비우기, 업데이트 설치, 창 배치 중에도 Hop이 멈추지 않습니다."]
        case .th: text = ["ปุ่มตอบสนองทันทีที่คลิก: ปุ่มโหมดพับฝา โหมดระบายความร้อน VPN ตัวกรองเครือข่าย การล็อกแป้นพิมพ์ การเปิดเมื่อเข้าสู่ระบบ และการหยุดทดสอบความเร็ว หากระบบปฏิเสธ ปุ่มจะกลับคืนพร้อมแสดงเหตุผล", "การลบแอป การล้างถังขยะ การติดตั้งอัปเดต และการจัดหน้าต่างไม่ทำให้ Hop ค้างอีกต่อไป"]
        case .vi: text = ["Các nút phản hồi ngay khi bấm: nút gập máy, chế độ làm mát, VPN, bộ lọc mạng, khóa bàn phím, mở khi đăng nhập và dừng đo tốc độ. Thay đổi bị từ chối sẽ trở lại kèm lý do.", "Gỡ ứng dụng, dọn Thùng rác, cài bản cập nhật và xếp cửa sổ không còn làm Hop bị đứng."]
        case .hi: text = ["बटन क्लिक करते ही जवाब देते हैं: ढक्कन बंद मोड का बटन, कूलिंग मोड, VPN, नेटवर्क फ़िल्टर, कीबोर्ड लॉक, लॉगिन पर शुरू होना और स्पीड टेस्ट रोकना। अस्वीकार हुआ बदलाव कारण के साथ लौट आता है।", "ऐप हटाने, ट्रैश खाली करने, अपडेट इंस्टॉल करने और विंडो सजाने के दौरान Hop अब नहीं रुकता।"]
        case .id: text = ["Kontrol langsung merespons saat diklik: tombol tutup layar, mode pendinginan, VPN, filter jaringan, kunci keyboard, buka saat masuk, dan menghentikan uji kecepatan. Perubahan yang ditolak kembali dengan alasannya.", "Menghapus aplikasi, mengosongkan Tong Sampah, memasang pembaruan, dan menata jendela tidak lagi menahan Hop."]
        case .tr: text = ["Denetimler tıklar tıklamaz yanıt verir: kapak kapalı düğmesi, soğutma modları, VPN, ağ filtresi, klavye kilidi, oturum açılışında başlatma ve hız testini durdurma. Reddedilen değişiklik nedeniyle birlikte geri döner.", "Uygulama kaldırma, Çöp Sepeti’ni boşaltma, güncelleme kurma ve pencere yerleştirme artık Hop’u durdurmaz."]
        case .pl: text = ["Przyciski reagują od razu po kliknięciu: tryb zamkniętej pokrywy, tryby chłodzenia, VPN, filtr sieci, blokada klawiatury, uruchamianie przy logowaniu i zatrzymanie testu prędkości. Odrzucona zmiana wraca z podaniem przyczyny.", "Usuwanie aplikacji, opróżnianie kosza, instalowanie aktualizacji i układanie okien nie wstrzymują już Hop."]
        case .ar: text = ["تستجيب عناصر التحكم عند النقر: زر وضع الغطاء المغلق، وأوضاع التبريد، وVPN، ومرشح الشبكة، وقفل لوحة المفاتيح، والتشغيل عند تسجيل الدخول، وإيقاف اختبار السرعة. ويعود التغيير المرفوض مع سببه.", "لم تعد إزالة التطبيقات وإفراغ سلة المهملات وتثبيت التحديث وترتيب النوافذ توقف Hop."]
        case .he: text = ["הפקדים מגיבים מיד בלחיצה: כפתור מצב המכסה הסגור, מצבי הקירור, VPN, מסנן הרשת, נעילת המקלדת, פתיחה בכניסה ועצירת בדיקת המהירות. שינוי שנדחה חוזר עם הסיבה.", "הסרת אפליקציות, ריקון הפח, התקנת עדכון וסידור חלונות כבר לא עוצרים את Hop."]
        case .fa: text = ["کنترل‌ها با کلیک فوراً پاسخ می‌دهند: دکمهٔ حالت درِ بسته، حالت‌های خنک‌سازی، VPN، فیلتر شبکه، قفل صفحه‌کلید، اجرا هنگام ورود و توقف آزمون سرعت. تغییرِ ردشده با دلیلش برمی‌گردد.", "حذف برنامه‌ها، خالی کردن سطل زباله، نصب به‌روزرسانی و چیدن پنجره‌ها دیگر Hop را متوقف نمی‌کنند."]
        case .ur: text = ["کنٹرول کلک کرتے ہی جواب دیتے ہیں: بند ڈھکن کا بٹن، کولنگ موڈ، VPN، نیٹ ورک فلٹر، کی بورڈ لاک، لاگ ان پر کھلنا اور اسپیڈ ٹیسٹ روکنا۔ مسترد ہونے والی تبدیلی وجہ کے ساتھ واپس آ جاتی ہے۔", "ایپس ہٹانا، ردی کی ٹوکری خالی کرنا، اپ ڈیٹ انسٹال کرنا اور ونڈوز ترتیب دینا اب Hop کو نہیں روکتے۔"]
        case .sr: text = ["Контроле реагују на клик: дугме за затворен поклопац, режими хлађења, VPN, мрежни филтер, закључавање тастатуре, покретање при пријави и заустављање теста брзине. Одбијена промена се враћа уз разлог.", "Уклањање апликација, пражњење отпада, инсталирање ажурирања и распоређивање прозора више не заустављају Hop."]
        }
        return text.map { patchNewsText($0, lang: lang) }
    }

    static func patch253Text(_ lang: AppLanguage) -> [String] {
        let text: [String]
        switch lang {
        case .en: text = ["Personal plugins: import your own packages in Settings. Each starts disabled and asks for access before it runs.", "Cooling modes apply when selected, and the monitor shows the confirmed mode. Macs without fans say so.", "The lid switch and Awake timer work independently.", "Hover clipboard entries to preview text or images. Its shortcut is off by default."]
        case .ru: text = ["Личные плагины: импортируй свои файлы в настройках. Каждый плагин изначально выключен и запрашивает доступ перед запуском.", "Режим охлаждения применяется при выборе, а монитор показывает подтверждённый режим. На Mac без вентиляторов это указано явно.", "Кнопка крышки и таймер Awake работают независимо.", "Наведи на запись буфера, чтобы увидеть текст или изображение. Горячая клавиша буфера по умолчанию выключена."]
        case .de: text = ["Eigene Plugins: Pakete in den Einstellungen importieren. Jedes Plugin startet deaktiviert und fragt vor dem Ausführen nach Zugriff.", "Kühlmodi werden bei der Auswahl angewendet; der Monitor zeigt den bestätigten Modus. Macs ohne Lüfter weisen darauf hin.", "Deckelschalter und Awake-Timer arbeiten unabhängig voneinander.", "Bewege den Zeiger über einen Eintrag für eine Vorschau von Text oder Bildern. Der Kurzbefehl ist standardmäßig deaktiviert."]
        case .es: text = ["Plugins personales: importa tus archivos en los ajustes. Cada plugin empieza desactivado y pide acceso antes de ejecutarse.", "Los modos de refrigeración se aplican al elegirlos; el monitor muestra el modo confirmado. Los Mac sin ventiladores lo indican.", "El botón de la tapa y el temporizador Awake funcionan por separado.", "Pasa el cursor sobre una entrada del portapapeles para ver el texto o la imagen. Su atajo está desactivado por defecto."]
        case .pt: text = ["Plugins pessoais: importa os teus ficheiros nas definições. Cada plugin começa desligado e pede acesso antes de executar.", "Os modos de arrefecimento aplicam-se ao selecionar; o monitor mostra o modo confirmado. Os Mac sem ventoinhas indicam-no.", "O botão da tampa e o temporizador Awake funcionam de forma independente.", "Passa o cursor sobre uma entrada da área de transferência para ver o texto ou a imagem. O atalho vem desligado por predefinição."]
        case .fr: text = ["Plugins personnels : importez vos fichiers via Réglages. Chaque plugin est désactivé au départ et demande un accès avant de s’exécuter.", "Les modes de refroidissement s’appliquent dès leur sélection ; le moniteur affiche le mode confirmé. Les Mac sans ventilateur l’indiquent.", "Le bouton du capot et le minuteur Awake fonctionnent indépendamment.", "Survolez une entrée du presse-papiers pour voir son texte ou son image. Son raccourci est désactivé par défaut."]
        case .it: text = ["Plugin personali: importa i tuoi file nelle impostazioni. Ogni plugin parte disattivato e chiede l’accesso prima di eseguire.", "Le modalità di raffreddamento si applicano alla selezione; il monitor mostra quella confermata. I Mac senza ventole lo indicano.", "Il pulsante del coperchio e il timer Awake funzionano in modo indipendente.", "Passa sulle voci degli appunti per vedere testo o immagini. La scorciatoia è disattivata per impostazione predefinita."]
        case .nl: text = ["Persoonlijke plugins: importeer je bestanden in de instellingen. Elke plugin begint uitgeschakeld en vraagt vóór uitvoering om toegang.", "Koelmodi worden bij selectie toegepast; de monitor toont de bevestigde modus. Macs zonder ventilatoren geven dat aan.", "De dekselschakelaar en Awake-timer werken onafhankelijk van elkaar.", "Beweeg over klemborditems om tekst of afbeeldingen te bekijken. De sneltoets is standaard uitgeschakeld."]
        case .ja: text = ["個人用プラグイン：設定で自分のファイルを読み込めます。各プラグインは最初は無効で、実行前にアクセス許可を求めます。", "冷却モードは選択時に適用され、モニターには確認済みのモードが表示されます。ファンのないMacでは、その旨を表示します。", "ふたのスイッチとAwakeタイマーは独立して動作します。", "クリップボードの項目にカーソルを重ねると、テキストや画像をプレビューできます。ショートカットは初期状態で無効です。"]
        case .ko: text = ["개인 플러그인: 설정에서 파일을 가져올 수 있습니다. 각 플러그인은 처음에는 꺼져 있으며 실행 전에 접근 권한을 요청합니다.", "냉각 모드는 선택하면 적용되고 모니터에는 확인된 모드가 표시됩니다. 팬이 없는 Mac은 이를 명확히 안내합니다.", "덮개 스위치와 Awake 타이머는 독립적으로 작동합니다.", "클립보드 항목에 마우스를 올리면 텍스트나 이미지를 미리 볼 수 있습니다. 단축키는 기본적으로 꺼져 있습니다."]
        case .vi: text = ["Plugin cá nhân: nhập tệp của bạn trong cài đặt. Mỗi plugin ban đầu đều tắt và xin quyền truy cập trước khi chạy.", "Chế độ làm mát được áp dụng khi chọn; màn hình theo dõi hiển thị chế độ đã xác nhận. Mac không có quạt sẽ được thông báo rõ.", "Nút nắp máy và bộ hẹn giờ Awake hoạt động độc lập.", "Di chuột lên mục bảng nhớ tạm để xem trước văn bản hoặc hình ảnh. Phím tắt mặc định được tắt."]
        case .th: text = ["ปลั๊กอินส่วนตัว: นำเข้าไฟล์ของคุณในตั้งค่า ปลั๊กอินทุกตัวเริ่มต้นในสถานะปิดและขอสิทธิ์ก่อนทำงาน", "โหมดระบายความร้อนจะใช้เมื่อเลือก และหน้าตรวจสอบจะแสดงโหมดที่ยืนยันแล้ว หาก Mac ไม่มีพัดลมจะแจ้งให้ทราบชัดเจน", "สวิตช์ฝาเครื่องและตัวจับเวลา Awake ทำงานแยกกัน", "วางเมาส์เหนือรายการคลิปบอร์ดเพื่อดูตัวอย่างข้อความหรือรูปภาพ ปุ่มลัดปิดอยู่ตามค่าเริ่มต้น"]
        case .zh: text = ["个人插件：在设置中导入自己的文件。每个插件初始均为关闭状态，运行前会请求访问权限。", "选择散热模式后即会应用，监控面板显示已确认的模式。没有风扇的 Mac 会明确提示。", "合盖开关与 Awake 定时器独立工作。", "将鼠标悬停在剪贴板条目上可预览文字或图片。快捷键默认关闭。"]
        case .hi: text = ["निजी प्लगइन: सेटिंग में अपनी फ़ाइलें आयात करें। हर प्लगइन शुरू में बंद रहता है और चलने से पहले अनुमति माँगता है।", "चुनते ही कूलिंग मोड लागू होता है; मॉनिटर पुष्टि किया गया मोड दिखाता है। बिना पंखे वाले Mac पर यह साफ़ बताया जाता है।", "ढक्कन का स्विच और Awake टाइमर स्वतंत्र रूप से काम करते हैं।", "क्लिपबोर्ड प्रविष्टि पर माउस रखें तो पाठ या चित्र का पूर्वावलोकन दिखता है। इसका शॉर्टकट डिफ़ॉल्ट रूप से बंद है।"]
        case .id: text = ["Plugin pribadi: impor berkas sendiri di pengaturan. Setiap plugin awalnya nonaktif dan meminta akses sebelum berjalan.", "Mode pendinginan diterapkan saat dipilih; monitor menampilkan mode yang sudah dikonfirmasi. Mac tanpa kipas menampilkan keterangan yang jelas.", "Sakelar tutup dan timer Awake bekerja secara terpisah.", "Arahkan penunjuk ke entri papan klip untuk melihat teks atau gambar. Pintasannya nonaktif secara bawaan."]
        case .tr: text = ["Kişisel eklentiler: ayarlardan kendi dosyalarını içe aktar. Her eklenti başlangıçta kapalıdır ve çalışmadan önce erişim ister.", "Soğutma modu seçildiğinde uygulanır; monitör doğrulanan modu gösterir. Fansız Mac’lerde bu durum açıkça belirtilir.", "Kapak düğmesi ile Awake zamanlayıcısı birbirinden bağımsız çalışır.", "Metin veya görsel önizlemesi için pano öğesinin üzerine gel. Pano kısayolu varsayılan olarak kapalıdır."]
        case .pl: text = ["Własne wtyczki: importuj pliki w ustawieniach. Każda wtyczka jest początkowo wyłączona i przed uruchomieniem prosi o dostęp.", "Tryb chłodzenia działa po wybraniu, a monitor pokazuje potwierdzony tryb. Mac bez wentylatorów wyraźnie o tym informuje.", "Przełącznik pokrywy i minutnik Awake działają niezależnie.", "Najedź na wpis schowka, aby zobaczyć tekst lub obraz. Skrót schowka jest domyślnie wyłączony."]
        case .ar: text = ["إضافات شخصية: استورد ملفاتك من الإعدادات. تبدأ كل إضافة معطلة وتطلب الإذن قبل التشغيل.", "يُطبق وضع التبريد عند اختياره، وتعرض المراقبة الوضع المؤكد. ويوضح Mac الذي لا يحتوي على مراوح ذلك صراحةً.", "يعمل مفتاح الغطاء ومؤقت Awake بشكل مستقل.", "مرر المؤشر فوق عناصر الحافظة لمعاينة النص أو الصورة. اختصار الحافظة معطل افتراضيًا."]
        case .he: text = ["תוספים אישיים: מייבאים קבצים משלך בהגדרות. כל תוסף מתחיל כבוי ומבקש הרשאה לפני הפעלה.", "מצב הקירור מוחל עם הבחירה והניטור מציג את המצב שאושר. ב-Mac ללא מאווררים מופיעה הודעה ברורה.", "מתג המכסה וטיימר Awake פועלים בנפרד.", "מעבירים את הסמן מעל פריט בלוח כדי לראות תצוגה מקדימה של טקסט או תמונה. קיצור הלוח כבוי כברירת מחדל."]
        case .fa: text = ["افزونه‌های شخصی: فایل‌های خود را در تنظیمات وارد کنید. هر افزونه ابتدا خاموش است و پیش از اجرا اجازهٔ دسترسی می‌خواهد.", "حالت خنک‌سازی با انتخاب اعمال می‌شود و پایش، حالت تأییدشده را نشان می‌دهد. در Mac بدون فن، این موضوع روشن بیان می‌شود.", "کلید درِ دستگاه و زمان‌سنج Awake مستقل کار می‌کنند.", "نشانگر را روی مورد کلیپ‌بورد ببرید تا متن یا تصویر را پیش‌نمایش کنید. میان‌بر کلیپ‌بورد به‌طور پیش‌فرض خاموش است."]
        case .ur: text = ["ذاتی پلگ ان: ترتیبات میں اپنی فائلیں درآمد کریں۔ ہر پلگ ان پہلے بند ہوتا ہے اور چلنے سے پہلے رسائی کی اجازت مانگتا ہے۔", "کولنگ موڈ منتخب کرتے ہی لاگو ہوتا ہے اور مانیٹر تصدیق شدہ موڈ دکھاتا ہے۔ پنکھے کے بغیر Mac پر یہ بات واضح لکھی ہوتی ہے۔", "ڈھکن کا سوئچ اور Awake ٹائمر الگ الگ کام کرتے ہیں۔", "کلپ بورڈ اندراج پر ماؤس رکھ کر متن یا تصویر کا پیش منظر دیکھیں۔ اس کا شارٹ کٹ پہلے سے بند ہوتا ہے۔"]
        case .sr: text = ["Лични додаци: увези своје датотеке у подешавањима. Сваки додатак је прво искључен и тражи приступ пре покретања.", "Режим хлађења се примењује при избору, а монитор приказује потврђени режим. Mac без вентилатора то јасно наводи.", "Прекидач поклопца и Awake тајмер раде независно.", "Пређи преко ставке оставе да видиш текст или слику. Пречица оставе је подразумевано искључена."]
        }
        return text.map { patchNewsText($0, lang: lang) }
    }

    static func release26Text(_ lang: AppLanguage) -> [String] {
        let text: [String]
        switch lang {
        case .en: text = ["new prompter module: shows text to read over your screen while you stream or present", "fixed closed-lid and cooling bugs", "fixed other small bugs"]
        case .ru: text = ["новый модуль суфлёр: выводит текст для чтения поверх экрана во время трансляции или презентации", "исправлены ошибки закрытой крышки и охлаждения", "исправлены другие мелкие ошибки"]
        case .de: text = ["neues modul teleprompter: zeigt text zum ablesen über dem bildschirm, während du streamst oder präsentierst", "fehler bei geschlossenem deckel und kühlung behoben", "weitere kleine fehler behoben"]
        case .es: text = ["nuevo módulo teleprompter: muestra texto para leer sobre la pantalla mientras transmites o presentas", "errores corregidos de la tapa cerrada y la refrigeración", "otros pequeños errores corregidos"]
        case .pt: text = ["novo módulo teleprompter: mostra texto para ler sobre o ecrã durante uma transmissão ou apresentação", "erros corrigidos da tampa fechada e do arrefecimento", "outros pequenos erros corrigidos"]
        case .fr: text = ["nouveau module prompteur : affiche un texte à lire par-dessus l’écran pendant un direct ou une présentation", "erreurs corrigées : capot fermé, refroidissement", "autres petites erreurs corrigées"]
        case .it: text = ["nuovo modulo teleprompter: mostra un testo da leggere sopra lo schermo durante una diretta o una presentazione", "errori corretti del coperchio chiuso e del raffreddamento", "altri piccoli errori corretti"]
        case .zh: text = ["新模块提词器：直播或演示时在屏幕上方显示供朗读的文字", "修复了合盖和散热的问题", "修复了其他小问题"]
        case .ja: text = ["新モジュール・プロンプター：配信やプレゼン中に、読み上げ用のテキストを画面の上に表示します", "ふたを閉じたモードと冷却の不具合を修正", "その他の細かな不具合を修正"]
        case .nl: text = ["nieuwe module prompter: toont tekst om voor te lezen boven je scherm tijdens een stream of presentatie", "fouten met gesloten klep en koeling verholpen", "andere kleine fouten verholpen"]
        case .ko: text = ["새 모듈 프롬프터: 방송이나 발표 중에 화면 위에 읽을 텍스트를 띄웁니다", "덮개를 닫은 상태와 냉각 오류 수정", "기타 사소한 오류 수정"]
        case .th: text = ["โมดูลพรอมพ์เตอร์ใหม่: แสดงข้อความให้อ่านทับบนหน้าจอระหว่างสตรีมหรือนำเสนอ", "แก้ไขข้อผิดพลาดของโหมดปิดฝาและการระบายความร้อน", "แก้ไขข้อผิดพลาดเล็กน้อยอื่น ๆ"]
        case .vi: text = ["mô-đun máy nhắc chữ mới: hiện văn bản để đọc ngay trên màn hình khi bạn phát trực tiếp hoặc thuyết trình", "sửa lỗi đóng nắp và làm mát", "sửa các lỗi nhỏ khác"]
        case .hi: text = ["नया प्रॉम्प्टर मॉड्यूल: लाइव स्ट्रीम या प्रेज़ेंटेशन के दौरान स्क्रीन के ऊपर पढ़ने के लिए टेक्स्ट दिखाता है", "ढक्कन बंद मोड और कूलिंग की गड़बड़ियाँ ठीक की गईं", "अन्य छोटी गड़बड़ियाँ ठीक की गईं"]
        case .id: text = ["modul prompter baru: menampilkan teks untuk dibaca di atas layar saat siaran atau presentasi", "perbaikan bug tutup tertutup dan pendinginan", "perbaikan bug kecil lainnya"]
        case .tr: text = ["yeni prompter modülü: yayın ya da sunum sırasında ekranın üstünde okunacak metni gösterir", "kapak kapalı modu ve soğutma hataları düzeltildi", "diğer küçük hatalar düzeltildi"]
        case .pl: text = ["nowy moduł prompter: pokazuje tekst do czytania nad ekranem podczas transmisji lub prezentacji", "poprawiono błędy zamkniętej pokrywy i chłodzenia", "poprawiono inne drobne błędy"]
        case .ar: text = ["وحدة الملقّن الجديدة: تعرض نصًا للقراءة فوق الشاشة أثناء البث أو العرض التقديمي", "إصلاح أخطاء الغطاء المغلق والتبريد", "إصلاح أخطاء صغيرة أخرى"]
        case .he: text = ["מודול טלפרומפטר חדש: מציג טקסט לקריאה מעל המסך בזמן שידור או מצגת", "תוקנו באגים של מכסה סגור וקירור", "תוקנו באגים קטנים נוספים"]
        case .fa: text = ["ماژول تازهٔ تله‌پرامپتر: هنگام پخش زنده یا ارائه، متنی برای خواندن روی صفحه نشان می‌دهد", "اشکالات درِ بسته و خنک‌سازی رفع شد", "اشکالات کوچک دیگر رفع شد"]
        case .ur: text = ["نیا پرامپٹر ماڈیول: لائیو نشریے یا پریزنٹیشن کے دوران اسکرین کے اوپر پڑھنے کے لیے متن دکھاتا ہے", "ڈھکن بند اور کولنگ کی خامیاں درست کی گئیں", "دیگر چھوٹی خامیاں درست کی گئیں"]
        case .sr: text = ["нови модул телепромптер: приказује текст за читање преко екрана током стримовања или презентације", "исправљене грешке затвореног поклопца и хлађења", "исправљене и друге мање грешке"]
        }
        return text.map { patchNewsText($0, lang: lang) }
    }

    static func news25Notes(_ lang: AppLanguage, previous: String) -> String {
        "2.6.3 – 2026-12-27\n\n" + patch263Text(lang).map { "• " + $0 }.joined(separator: "\n\n") + "\n\n"
            + "2.6.2 – 2026-12-13\n\n" + patch262Text(lang).map { "• " + $0 }.joined(separator: "\n\n") + "\n\n"
            + "2.6.1 – 2026-12-12\n\n" + patch261Text(lang).map { "• " + $0 }.joined(separator: "\n\n") + "\n\n"
            + "2.6.0 – 2026-12-03\n\n" + release26Text(lang).map { "• " + $0 }.joined(separator: "\n\n") + "\n\n"
            + "2.5.10 – 2026-11-30\n\n" + patch2510Text(lang).map { "• " + $0 }.joined(separator: "\n\n") + "\n\n"
            + "2.5.9 – 2026-11-25\n\n" + patch259Text(lang).map { "• " + $0 }.joined(separator: "\n\n") + "\n\n"
            + "2.5.8 – 2026-11-24\n\n" + patch258Text(lang).map { "• " + $0 }.joined(separator: "\n\n") + "\n\n"
            + "2.5.7 – 2026-11-23\n\n" + patch257Text(lang).map { "• " + $0 }.joined(separator: "\n\n") + "\n\n"
            + "2.5.6 – 2026-11-18\n\n" + patch256Text(lang).map { "• " + $0 }.joined(separator: "\n\n") + "\n\n"
            + "2.5.5 – 2026-11-18\n\n" + patch255Text(lang).map { "• " + $0 }.joined(separator: "\n\n") + "\n\n"
            + "2.5.4 – 2026-11-18\n\n• " + patch254Text(lang) + "\n\n"
            + "2.5.3 – 2026-11-18\n\n" + patch253Text(lang).map { "• " + $0 }.joined(separator: "\n\n") + "\n\n"
            + "2.5.2 – 2026-11-16\n\n" + (0..<3).map { "• " + news252Text(lang, $0) }.joined(separator: "\n\n")
            + "\n\n2.5.1 – 2026-11-16\n\n• " + news251Text(lang) + "\n\n2.5.0 – 2026-11-16\n\n"
            + (0..<3).map { "• " + news25Text(lang, $0) }.joined(separator: "\n\n")
            + "\n\n" + previous
    }

    static func news252Text(_ lang: AppLanguage, _ index: Int) -> String {
        let rows: [String]
        switch lang {
        case .en: rows = ["Closed-lid mode switches faster with system confirmation. Errors appear under Awake.", "Switching audio outputs no longer blocks the menu or Quit while an old audio engine is released.", "Clipboard: hover to preview text or an image. Previews fit their content and truncate long text."]
        case .ru: rows = ["Режим закрытой крышки переключается быстрее с подтверждением системы. Ошибки отображаются под Awake.", "Смена аудиовыхода больше не блокирует меню и выход из Hop при освобождении прежнего аудиодвижка.", "Буфер обмена: наведи на запись, чтобы увидеть текст или картинку. Размер превью зависит от содержимого, длинный текст обрезается."]
        case .de: rows = ["Der Deckelmodus wechselt schneller. Das System bestätigt weiterhin jeden Wechsel. Fehler erscheinen unter Awake.", "Beim Freigeben der bisherigen Audio-Engine bleiben Menü und Beenden nach einem Ausgangswechsel verfügbar.", "Zwischenablage: Vorschauen zeigen Text und Bilder. Ihre Größe passt zum Inhalt; lange Texte werden gekürzt."]
        case .es: rows = ["El modo de tapa cerrada cambia más rápido con confirmación del sistema. Los errores aparecen debajo de Awake.", "Al cambiar la salida de audio, liberar el motor anterior ya no bloquea el menú ni la salida de Hop.", "Portapapeles: pasa el cursor para ver texto o imágenes. La vista previa se ajusta al contenido y recorta textos largos."]
        case .pt: rows = ["O modo de tampa fechada muda mais depressa com confirmação do sistema. Os erros aparecem sob Awake.", "Ao mudar a saída de áudio, libertar o motor anterior deixa de bloquear o menu ou a saída do Hop.", "Área de transferência: passa o cursor para ver texto ou imagens. A pré-visualização ajusta-se ao conteúdo e encurta textos longos."]
        case .fr: rows = ["Le mode capot fermé bascule plus vite. Le système confirme chaque changement. Les erreurs apparaissent sous Awake.", "Après un changement de sortie audio, la libération de l’ancien moteur ne bloque plus le menu ni la fermeture de Hop.", "Presse-papiers : survolez un élément pour voir son texte ou son image. L’aperçu s’adapte au contenu et abrège les textes longs."]
        case .it: rows = ["La modalità a coperchio chiuso cambia più rapidamente con conferma del sistema. Gli errori appaiono sotto Awake.", "Cambiando uscita audio, il rilascio del motore precedente non blocca più il menu o la chiusura di Hop.", "Appunti: passa il puntatore per vedere testo o immagini. L’anteprima si adatta al contenuto e abbrevia i testi lunghi."]
        case .zh: rows = ["合盖模式切换更快，并保留系统确认。错误显示在 Awake 下方。", "切换音频输出时，释放旧音频引擎不再阻塞菜单或退出 Hop。", "剪贴板：悬停可预览文本或图片。预览大小随内容调整，过长文本会截断。"]
        case .ja: rows = ["蓋を閉じた状態のモードがシステムの確認を維持したまま速く切り替わります。エラーは Awake の下に表示されます。", "音声出力の切り替えで古い音声エンジンを解放するときも、メニューや Hop の終了が応答します。", "クリップボード：項目にポインタを合わせるとテキストや画像をプレビューできます。内容に合うサイズで表示し、長いテキストは省略します。"]
        case .nl: rows = ["De modus voor een gesloten klep schakelt sneller met systeembevestiging. Fouten verschijnen onder Awake.", "Bij het wisselen van audio-uitgang blokkeert het vrijgeven van de vorige audio-engine het menu en afsluiten niet meer.", "Klembord: beweeg de aanwijzer over een item voor een tekst- of afbeeldingsvoorbeeld. Het voorbeeld past bij de inhoud en kort lange tekst in."]
        case .ko: rows = ["덮개를 닫은 상태의 모드가 시스템 확인을 유지하며 더 빠르게 전환됩니다. 오류는 Awake 아래에 표시됩니다.", "오디오 출력을 전환할 때 이전 오디오 엔진을 해제해도 메뉴나 Hop 종료가 멈추지 않습니다.", "클립보드: 항목에 포인터를 올려 텍스트나 이미지를 미리 봅니다. 내용에 맞춰 크기가 조절되고 긴 텍스트는 잘립니다."]
        case .th: rows = ["โหมดปิดฝาสลับเร็วขึ้นพร้อมการยืนยันจากระบบ ข้อผิดพลาดแสดงใต้ Awake", "เมื่อเปลี่ยนเอาต์พุตเสียง การปล่อยเอนจินเสียงเดิมจะไม่ทำให้เมนูหรือการออกจาก Hop ค้างอีกต่อไป", "คลิปบอร์ด: เลื่อนตัวชี้เหนือรายการเพื่อดูข้อความหรือรูปภาพ ตัวอย่างปรับขนาดตามเนื้อหาและตัดข้อความที่ยาวเกินไป"]
        case .vi: rows = ["Chế độ đóng nắp chuyển nhanh hơn với xác nhận của hệ thống. Lỗi xuất hiện bên dưới Awake.", "Khi đổi đầu ra âm thanh, việc giải phóng bộ máy âm thanh cũ không còn làm treo menu hoặc thao tác thoát Hop.", "Bộ nhớ tạm: di chuột để xem trước văn bản hoặc hình ảnh. Kích thước phù hợp nội dung và văn bản dài được rút gọn."]
        case .hi: rows = ["बंद ढक्कन वाला मोड सिस्टम की पुष्टि के साथ तेज़ी से बदलता है। त्रुटियाँ Awake के नीचे दिखती हैं।", "ऑडियो आउटपुट बदलने पर पुराने ऑडियो इंजन को छोड़ने से अब मेन्यू या Hop से बाहर निकलना नहीं अटकता।", "क्लिपबोर्ड: टेक्स्ट या तस्वीर का पूर्वावलोकन देखने के लिए पॉइंटर रखें। आकार सामग्री के अनुसार बदलता है और लंबा टेक्स्ट छोटा दिखता है।"]
        case .id: rows = ["Mode tutup tertutup berganti lebih cepat dengan konfirmasi sistem. Kesalahan muncul di bawah Awake.", "Saat mengganti keluaran audio, pelepasan mesin audio lama tidak lagi membekukan menu atau penutupan Hop.", "Papan klip: arahkan penunjuk untuk melihat teks atau gambar. Pratinjau menyesuaikan isinya dan memotong teks panjang."]
        case .tr: rows = ["Kapak kapalı modu sistem onayıyla daha hızlı değişir. Hatalar Awake altında görünür.", "Ses çıkışı değiştirilirken eski ses motorunun serbest bırakılması artık menüyü veya Hop’tan çıkışı engellemez.", "Pano: metni veya resmi önizlemek için üzerine gelin. Önizleme içeriğe göre boyutlanır ve uzun metni kısaltır."]
        case .pl: rows = ["Tryb zamkniętej pokrywy przełącza się szybciej z potwierdzeniem systemu. Błędy pojawiają się pod Awake.", "Przy zmianie wyjścia audio zwalnianie poprzedniego silnika dźwięku nie blokuje już menu ani zamykania Hop.", "Schowek: najedź na wpis, aby zobaczyć tekst lub obraz. Podgląd dopasowuje rozmiar do treści i skraca długi tekst."]
        case .ar: rows = ["يتبدل وضع الغطاء المغلق بسرعة أكبر مع تأكيد النظام. تظهر الأخطاء أسفل Awake.", "عند تغيير مخرج الصوت، لم يعد تحرير محرك الصوت السابق يجمّد القائمة أو الخروج من Hop.", "الحافظة: مرر المؤشر لمعاينة النص أو الصورة. يتكيف حجم المعاينة مع المحتوى ويختصر النص الطويل."]
        case .he: rows = ["מצב מכסה סגור מתחלף מהר יותר עם אישור המערכת. שגיאות מופיעות מתחת ל־Awake.", "בהחלפת פלט שמע, שחרור מנוע השמע הקודם כבר לא חוסם את התפריט או את סגירת Hop.", "לוח: רחפו מעל רשומה לתצוגה מקדימה של טקסט או תמונה. הגודל מותאם לתוכן וטקסט ארוך מקוצר."]
        case .fa: rows = ["حالت درِ بسته با تأیید سیستم سریع‌تر تغییر می‌کند. خطاها زیر Awake نمایش داده می‌شوند.", "هنگام تغییر خروجی صدا، آزاد کردن موتور صوتی قبلی دیگر منو یا خروج از Hop را متوقف نمی‌کند.", "کلیپ‌بورد: نشانگر را روی مورد ببرید تا متن یا تصویر را ببینید. اندازهٔ پیش‌نمایش با محتوا تنظیم و متن بلند کوتاه می‌شود."]
        case .ur: rows = ["بند ڈھکن والا موڈ سسٹم کی تصدیق کے ساتھ زیادہ تیزی سے بدلتا ہے۔ غلطیاں Awake کے نیچے دکھائی دیتی ہیں۔", "آڈیو آؤٹ پٹ بدلتے وقت پرانے آڈیو انجن کو چھوڑنے سے اب مینو یا Hop بند کرنا نہیں اٹکتا۔", "کلپ بورڈ: متن یا تصویر کا پیش منظر دیکھنے کے لیے پوائنٹر رکھیں۔ سائز مواد کے مطابق بدلتا ہے اور لمبا متن مختصر دکھتا ہے۔"]
        case .sr: rows = ["Режим затвореног поклопца пребацује се брже уз потврду система. Грешке се приказују испод Awake.", "При промени аудио-излаза, ослобађање претходног аудио-мотора више не блокира мени или излазак из Hop-а.", "Остава: пређи показивачем преко ставке да видиш текст или слику. Преглед се прилагођава садржају и скраћује дуг текст."]
        }
        return patchNewsText(rows[index], lang: lang)
    }

    static func news251Text(_ lang: AppLanguage) -> String {
        let text: String
        switch lang {
        case .en: text = "The permission banner for cooling and closed-lid mode updates when you reopen the panel."
        case .ru: text = "Плашка разрешения для охлаждения и режима закрытой крышки обновляется при открытии панели."
        case .de: text = "Die Freigabeanzeige für Lüfter und Deckelmodus wird beim Öffnen des Panels aktualisiert."
        case .es: text = "El aviso de permiso para la refrigeración y el modo de tapa cerrada se actualiza al volver a abrir el panel."
        case .pt: text = "O aviso de permissão para o arrefecimento e o modo de tampa fechada é atualizado ao reabrir o painel."
        case .fr: text = "Le statut des autorisations des ventilateurs et du mode capot fermé s’actualise à l’ouverture du panneau."
        case .it: text = "L’avviso di autorizzazione per il raffreddamento e la modalità a coperchio chiuso si aggiorna riaprendo il pannello."
        case .zh: text = "重新打开面板时，会更新散热和合盖模式的权限提示。"
        case .ja: text = "パネルを開き直すと、冷却と蓋を閉じた状態での動作に必要な許可の表示が更新されます。"
        case .nl: text = "De toestemmingsmelding voor koeling en werken met gesloten klep wordt bijgewerkt wanneer je het paneel opnieuw opent."
        case .ko: text = "패널을 다시 열면 냉각 및 덮개를 닫은 상태의 작동 권한 안내가 갱신됩니다."
        case .th: text = "แถบแจ้งสิทธิ์สำหรับการระบายความร้อนและโหมดปิดฝาจะอัปเดตเมื่อเปิดแผงอีกครั้ง"
        case .vi: text = "Thông báo quyền cho tính năng làm mát và chế độ đóng nắp được cập nhật khi mở lại bảng điều khiển."
        case .hi: text = "पैनल दोबारा खोलने पर कूलिंग और बंद ढक्कन वाले मोड की अनुमति का संदेश अपडेट होता है।"
        case .id: text = "Pemberitahuan izin untuk pendinginan dan mode tutup tertutup diperbarui saat panel dibuka kembali."
        case .tr: text = "Soğutma ve kapak kapalı modu için izin bildirimi, panel yeniden açıldığında güncellenir."
        case .pl: text = "Komunikat o uprawnieniu do chłodzenia i pracy z zamkniętą pokrywą odświeża się po ponownym otwarciu panelu."
        case .ar: text = "يتحدث تنبيه الإذن للتبريد ووضع الغطاء المغلق عند فتح اللوحة من جديد."
        case .he: text = "הודעת ההרשאה לקירור ולמצב מכסה סגור מתעדכנת כשפותחים שוב את החלונית."
        case .fa: text = "پیام مجوز خنک‌سازی و حالت درِ بسته با باز کردن دوبارهٔ پنل به‌روز می‌شود."
        case .ur: text = "پینل دوبارہ کھولنے پر کولنگ اور بند ڈھکن والے موڈ کی اجازت کا پیغام تازہ ہوتا ہے۔"
        case .sr: text = "Обавештење о дозволи за хлађење и рад са затвореним поклопцем освежава се при поновном отварању панела."
        }
        return patchNewsText(text, lang: lang)
    }

    static func patchNewsText(_ text: String, lang: AppLanguage) -> String {
        let additional: Set<String>
        switch lang {
        case .en: additional = ["an", "the", "of", "to", "in", "on", "for", "with", "from", "and", "or"]
        case .de: additional = ["und", "oder", "der", "die", "das", "ein", "eine", "mit", "für", "von", "zu", "nach", "bei", "beim", "des"]
        case .fr: additional = ["le", "la", "les", "du", "de", "des", "un", "une", "au", "aux", "en", "et", "ou", "pour", "sur", "dans", "avec", "à"]
        default: additional = []
        }
        return HangingWords.glued(text, shortWords: shortWords(lang).union(additional), trailing: trailingWords(lang))
    }

    static func news25Text(_ lang: AppLanguage, _ index: Int) -> String {
        let rows: [String]
        switch lang {
        case .en: rows = ["set fan speeds or control them by CPU temperature", "closed-lid mode stops at 10% battery, on overheating or if Hop stops responding", "open clipboard history with ⌘⇧C and copy a result with ⌘1–⌘9"]
        case .ru: rows = ["задай обороты вентиляторов или регулируй их по температуре CPU", "при закрытой крышке запрет сна снимается при заряде 10%, перегреве или зависании Hop", "открывай историю буфера через ⌘⇧C и копируй результат через ⌘1–⌘9"]
        case .de: rows = ["lüfterdrehzahl festlegen oder nach CPU-Temperatur regeln", "der Modus bei geschlossenem Deckel endet bei 10 % Akku, Überhitzung oder wenn Hop nicht mehr reagiert", "Zwischenablage mit ⌘⇧C öffnen und Treffer mit ⌘1–⌘9 kopieren"]
        case .es: rows = ["ajusta los ventiladores o contrólalos por la temperatura de la CPU", "el modo con tapa cerrada termina al 10 % de batería, por sobrecalentamiento o si Hop no responde", "abre el historial con ⌘⇧C y copia un resultado con ⌘1–⌘9"]
        case .pt: rows = ["define a velocidade das ventoinhas ou regula pela temperatura da CPU", "o modo de tampa fechada termina com 10 % de bateria, sobreaquecimento ou se o Hop deixar de responder", "abre o histórico com ⌘⇧C e copia um resultado com ⌘1–⌘9"]
        case .fr: rows = ["réglez les ventilateurs ou suivez la température du CPU", "le mode capot fermé s’arrête à 10 % de batterie, en cas de surchauffe ou si Hop ne répond plus", "ouvrez l’historique avec ⌘⇧C et copiez un résultat avec ⌘1–⌘9"]
        case .it: rows = ["imposta le ventole o regolale in base alla temperatura CPU", "la modalità a coperchio chiuso termina al 10% di batteria, per surriscaldamento o se Hop non risponde", "apri la cronologia con ⌘⇧C e copia un risultato con ⌘1–⌘9"]
        case .zh: rows = ["设置风扇转速或按 CPU 温度调节", "合盖模式会在电量降至 10%、过热或 Hop 无响应时结束", "使用 ⌘⇧C 打开剪贴板历史，使用 ⌘1–⌘9 复制结果"]
        case .ja: rows = ["ファンの回転数を設定するか CPU 温度に応じて制御", "蓋を閉じた動作はバッテリー残量 10%、過熱、または Hop が応答しなくなったときに終了", "履歴は ⌘⇧C で開き、項目は ⌘1–⌘9 でコピー"]
        case .nl: rows = ["stel ventilatorsnelheden in of regel ze op CPU-temperatuur", "de gesloten-klepmodus stopt bij 10% batterij, oververhitting of als Hop niet meer reageert", "open de geschiedenis met ⌘⇧C en kopieer met ⌘1–⌘9"]
        case .ko: rows = ["팬 속도를 설정하거나 CPU 온도로 제어하세요", "배터리 10%, 과열 또는 Hop이 응답하지 않으면 덮개를 닫은 상태의 실행을 종료", "⌘⇧C로 기록을 열고 ⌘1–⌘9로 결과를 복사하세요"]
        case .th: rows = ["ตั้งความเร็วพัดลมหรือควบคุมตามอุณหภูมิ CPU", "โหมดปิดฝาหยุดเมื่อแบตเตอรี่เหลือ 10% เครื่องร้อนเกินไป หรือ Hop ไม่ตอบสนอง", "เปิดประวัติด้วย ⌘⇧C แล้วคัดลอกผลลัพธ์ด้วย ⌘1–⌘9"]
        case .vi: rows = ["đặt tốc độ quạt hoặc điều khiển theo nhiệt độ CPU", "chế độ đóng nắp dừng khi pin còn 10%, máy quá nóng hoặc Hop không phản hồi", "mở lịch sử bằng ⌘⇧C và sao chép kết quả bằng ⌘1–⌘9"]
        case .hi: rows = ["पंखे की गति तय करें या CPU तापमान के अनुसार नियंत्रित करें", "ढक्कन बंद मोड 10% बैटरी, अधिक गर्मी या Hop के जवाब न देने पर बंद होता है", "⌘⇧C से इतिहास खोलें और ⌘1–⌘9 से परिणाम कॉपी करें"]
        case .id: rows = ["atur kecepatan kipas atau kendalikan berdasarkan suhu CPU", "mode tutup tertutup berhenti saat baterai 10%, terlalu panas, atau Hop tidak merespons", "buka riwayat dengan ⌘⇧C dan salin hasil dengan ⌘1–⌘9"]
        case .tr: rows = ["fan hızlarını ayarlayın veya CPU sıcaklığına göre kontrol edin", "kapak kapalı modu %10 pilde, aşırı ısınmada veya Hop yanıt vermediğinde sona erer", "geçmişi ⌘⇧C ile açın ve ⌘1–⌘9 ile kopyalayın"]
        case .pl: rows = ["ustaw obroty wentylatorów lub steruj temperaturą CPU", "tryb zamkniętej pokrywy kończy się przy 10% baterii, przegrzaniu lub braku odpowiedzi Hop", "otwórz historię przez ⌘⇧C i kopiuj wyniki przez ⌘1–⌘9"]
        case .ar: rows = ["اضبط سرعة المراوح أو تحكم بها حسب حرارة CPU", "يتوقف وضع الغطاء المغلق عند بطارية 10% أو ارتفاع الحرارة أو عدم استجابة Hop", "افتح سجل الحافظة عبر ⌘⇧C وانسخ النتيجة عبر ⌘1–⌘9"]
        case .he: rows = ["הגדר מהירות מאווררים או שלוט לפי טמפרטורת CPU", "מצב המכסה הסגור נעצר ב־10% סוללה, בהתחממות יתר או כש־Hop אינו מגיב", "פתח את ההיסטוריה עם ⌘⇧C והעתק תוצאה עם ⌘1–⌘9"]
        case .fa: rows = ["سرعت فن را تنظیم کنید یا بر اساس دمای CPU کنترل کنید", "حالت درِ بسته با باتری 10٪، گرمای بیش از حد یا پاسخ ندادن Hop پایان می‌یابد", "تاریخچه را با ⌘⇧C باز و نتیجه را با ⌘1–⌘9 کپی کنید"]
        case .ur: rows = ["پنکھے کی رفتار مقرر کریں یا CPU کے درجہ حرارت سے کنٹرول کریں", "بند ڈھکن کا موڈ 10% بیٹری، زیادہ گرمی یا Hop کے جواب نہ دینے پر بند ہو جاتا ہے", "تاریخ ⌘⇧C سے کھولیں اور نتیجہ ⌘1–⌘9 سے کاپی کریں"]
        case .sr: rows = ["подеси обртаје вентилатора или их регулиши према температури CPU", "рад са затвореним поклопцем стаје при 10% батерије, прегревању или ако Hop не одговара", "отвори историју преко ⌘⇧C и копирај резултат преко ⌘1–⌘9"]
        }
        let english: Set<String> = ["an", "the", "of", "to", "in", "on", "for", "with", "from", "without", "through", "and", "or", "by"]
        return HangingWords.glued(rows[index], shortWords: shortWords(lang).union(lang == .en ? english : []),
                                  trailing: trailingWords(lang))
    }

}
extension String {
    /// For system surfaces (NSMenu, notifications): first letter uppercased,
    /// the rest kept as is. Inside the panel the signature lowercase stays.
    var capitalizedFirst: String {
        guard let letter = firstIndex(where: { character in
            !character.unicodeScalars.allSatisfy(\.properties.isDefaultIgnorableCodePoint)
        }) else { return self }
        return self[..<letter] + self[letter].uppercased() + self[index(after: letter)...]
    }
}

enum PluginText: Int, CaseIterable {
    case title, importFile, catalog, install, enable, disable, remove, approve, cancel, empty
    case permissions, paused, off, running, incompatible, error, recovery, local, appearance, panel, timerRead, timerControl, systemRead, news
    case memoryError, overview, repository, contribute, noMatches
}

enum PluginCopy {
    static func text(_ key: PluginText, _ language: AppLanguage = L10n.current) -> String {
        if let library = PluginLibraryCopy.text(key, language) { return library }
        if key == .memoryError { return L10n.gluedPluginText(memoryError(language), language) }
        let values: [String]
        switch language {
        case .en: values = ["plugins", "import plugin", "browse catalog", "install", "enable", "disable", "remove", "allow and enable", "cancel", "No plugins installed.", "requested access", "paused — enable to retry", "off", "running", "requires a newer Hop", "The plugin could not run. Check the package or try again.", "disable all plugins", "local file", "appearance", "panel layout", "read timer", "start and stop timers", "read system readings", "plugins: customize panels. Automate timer breaks. Each plugin starts off"]
        case .ru: values = ["плагины", "импортировать плагин", "открыть каталог", "установить", "включить", "выключить", "удалить", "разрешить и включить", "отмена", "Плагины не установлены.", "запрашиваемый доступ", "приостановлен — включи для повтора", "выключен", "работает", "нужна новая версия Hop", "Плагин не удалось запустить. Проверь файл или повтори попытку.", "выключить все плагины", "локальный файл", "оформление", "раскладка панели", "читать таймер", "запускать и останавливать таймеры", "читать показатели системы", "плагины: настройка панели и автоматические перерывы таймера; каждый плагин изначально выключен"]
        case .de: values = ["Plugins", "Plugin importieren", "Katalog öffnen", "installieren", "aktivieren", "deaktivieren", "entfernen", "erlauben und aktivieren", "abbrechen", "Keine Plugins installiert.", "angeforderter Zugriff", "pausiert — zum Wiederholen aktivieren", "aus", "aktiv", "neueres Hop erforderlich", "Plugin konnte nicht starten. Datei prüfen oder erneut versuchen.", "alle Plugins deaktivieren", "lokale Datei", "Darstellung", "Panel-Anordnung", "Timer lesen", "Timer starten und stoppen", "Systemwerte lesen", "Plugins: Panel anpassen und Timerpausen automatisieren; jedes Plugin ist zunächst aus"]
        case .es: values = ["plugins", "importar plugin", "abrir catálogo", "instalar", "activar", "desactivar", "eliminar", "permitir y activar", "cancelar", "No hay plugins instalados.", "acceso solicitado", "en pausa — activa para reintentar", "desactivado", "activo", "requiere un Hop más reciente", "No se pudo iniciar el plugin. Revisa el archivo o reintenta.", "desactivar todos los plugins", "archivo local", "apariencia", "disposición del panel", "leer temporizador", "iniciar y parar temporizadores", "leer datos del sistema", "plugins: personaliza el panel y automatiza descansos; todos empiezan desactivados"]
        case .pt: values = ["plugins", "importar plugin", "abrir catálogo", "instalar", "ativar", "desativar", "remover", "permitir e ativar", "cancelar", "Nenhum plugin instalado.", "acesso solicitado", "em pausa — ative para tentar novamente", "desativado", "ativo", "requer um Hop mais recente", "Não foi possível iniciar o plugin. Verifique o ficheiro ou tente novamente.", "desativar todos os plugins", "ficheiro local", "aparência", "disposição do painel", "ler temporizador", "iniciar e parar temporizadores", "ler dados do sistema", "plugins: personalize o painel e automatize pausas; todos começam desativados"]
        case .fr: values = ["plugins", "importer un plugin", "ouvrir le catalogue", "installer", "activer", "désactiver", "supprimer", "autoriser et activer", "annuler", "Aucun plugin installé.", "accès demandé", "en pause — activer pour réessayer", "désactivé", "actif", "nécessite un Hop plus récent", "Le plugin n’a pas pu démarrer. Vérifiez le fichier ou réessayez.", "désactiver tous les plugins", "fichier local", "apparence", "disposition du panneau", "lire le minuteur", "démarrer et arrêter les minuteurs", "lire les données système", "plugins : personnalisez le panneau et automatisez les pauses ; tous sont désactivés au départ"]
        case .it: values = ["plugin", "importa plugin", "apri catalogo", "installa", "attiva", "disattiva", "rimuovi", "consenti e attiva", "annulla", "Nessun plugin installato.", "accesso richiesto", "in pausa — attiva per riprovare", "disattivato", "attivo", "richiede un Hop più recente", "Impossibile avviare il plugin. Controlla il file o riprova.", "disattiva tutti i plugin", "file locale", "aspetto", "disposizione pannello", "leggere timer", "avviare e fermare timer", "leggere dati di sistema", "plugin: personalizza il pannello e automatizza le pause; ogni plugin parte disattivato"]
        case .zh: values = ["插件", "导入插件", "打开目录", "安装", "启用", "停用", "移除", "允许并启用", "取消", "尚未安装插件。", "请求的权限", "已暂停 — 启用以重试", "已停用", "运行中", "需要更新版本的 Hop", "插件无法运行。请检查文件或重试。", "停用所有插件", "本地文件", "外观", "面板布局", "读取计时器", "启动和停止计时器", "读取系统数据", "插件：自定义面板并自动安排计时休息；所有插件默认停用"]
        case .ja: values = ["プラグイン", "プラグインを読み込む", "カタログを開く", "インストール", "有効にする", "無効にする", "削除", "許可して有効にする", "キャンセル", "プラグインは未インストールです。", "要求するアクセス", "一時停止 — 有効にして再試行", "無効", "実行中", "新しい Hop が必要です", "プラグインを起動できません。ファイルを確認するか再試行してください。", "すべてのプラグインを無効にする", "ローカルファイル", "外観", "パネル配置", "タイマーの読み取り", "タイマーの開始と停止", "システム情報の読み取り", "プラグイン：パネルを変更し休憩タイマーを自動化。初期状態ではすべて無効です"]
        case .nl: values = ["plugins", "plugin importeren", "catalogus openen", "installeren", "inschakelen", "uitschakelen", "verwijderen", "toestaan en inschakelen", "annuleren", "Geen plugins geïnstalleerd.", "gevraagde toegang", "gepauzeerd — inschakelen om opnieuw te proberen", "uit", "actief", "nieuwere Hop vereist", "De plugin kon niet starten. Controleer het bestand of probeer opnieuw.", "alle plugins uitschakelen", "lokaal bestand", "vormgeving", "paneelindeling", "timer lezen", "timers starten en stoppen", "systeemgegevens lezen", "plugins: pas het paneel aan en automatiseer pauzes; elke plugin begint uitgeschakeld"]
        case .ko: values = ["플러그인", "플러그인 가져오기", "카탈로그 열기", "설치", "켜기", "끄기", "제거", "허용하고 켜기", "취소", "설치된 플러그인이 없습니다.", "요청한 접근 권한", "일시 중지 — 켜서 다시 시도", "꺼짐", "실행 중", "최신 Hop이 필요합니다", "플러그인을 실행할 수 없습니다. 파일을 확인하거나 다시 시도하세요.", "모든 플러그인 끄기", "로컬 파일", "모양", "패널 배치", "타이머 읽기", "타이머 시작 및 중지", "시스템 정보 읽기", "플러그인: 패널 변경과 자동 휴식 타이머. 모든 플러그인은 처음에 꺼져 있습니다"]
        case .th: values = ["ปลั๊กอิน", "นำเข้าปลั๊กอิน", "เปิดแค็ตตาล็อก", "ติดตั้ง", "เปิดใช้", "ปิดใช้", "นำออก", "อนุญาตและเปิดใช้", "ยกเลิก", "ยังไม่ได้ติดตั้งปลั๊กอิน", "สิทธิ์ที่ร้องขอ", "หยุดชั่วคราว — เปิดใช้เพื่อลองใหม่", "ปิด", "กำลังทำงาน", "ต้องใช้ Hop รุ่นใหม่กว่า", "เริ่มปลั๊กอินไม่ได้ ตรวจสอบไฟล์หรือลองใหม่", "ปิดปลั๊กอินทั้งหมด", "ไฟล์ในเครื่อง", "รูปลักษณ์", "เค้าโครงแผง", "อ่านตัวจับเวลา", "เริ่มและหยุดตัวจับเวลา", "อ่านข้อมูลระบบ", "ปลั๊กอิน: ปรับแต่งแผงและตั้งเวลาพักอัตโนมัติ โดยเริ่มต้นปิดไว้ทั้งหมด"]
        case .vi: values = ["phần mở rộng", "nhập phần mở rộng", "mở danh mục", "cài đặt", "bật", "tắt", "gỡ", "cho phép và bật", "hủy", "Chưa cài phần mở rộng.", "quyền yêu cầu", "tạm dừng — bật để thử lại", "tắt", "đang chạy", "cần Hop mới hơn", "Không thể chạy phần mở rộng. Kiểm tra tệp hoặc thử lại.", "tắt mọi phần mở rộng", "tệp cục bộ", "giao diện", "bố cục bảng", "đọc bộ hẹn giờ", "bắt đầu và dừng hẹn giờ", "đọc dữ liệu hệ thống", "phần mở rộng: tùy chỉnh bảng và tự động hẹn giờ nghỉ; ban đầu đều tắt"]
        case .hi: values = ["प्लगइन", "प्लगइन आयात करें", "कैटलॉग खोलें", "इंस्टॉल करें", "चालू करें", "बंद करें", "हटाएँ", "अनुमति देकर चालू करें", "रद्द करें", "कोई प्लगइन इंस्टॉल नहीं है।", "माँगी गई पहुँच", "रुका — फिर प्रयास के लिए चालू करें", "बंद", "चल रहा है", "नया Hop चाहिए", "प्लगइन शुरू नहीं हुआ। फ़ाइल जाँचें या फिर प्रयास करें।", "सभी प्लगइन बंद करें", "स्थानीय फ़ाइल", "रंग-रूप", "पैनल लेआउट", "टाइमर पढ़ें", "टाइमर शुरू और बंद करें", "सिस्टम आँकड़े पढ़ें", "प्लगइन: पैनल बदलें और विराम टाइमर स्वचालित करें; शुरुआत में सभी बंद हैं"]
        case .id: values = ["plugin", "impor plugin", "buka katalog", "pasang", "aktifkan", "nonaktifkan", "hapus", "izinkan dan aktifkan", "batal", "Belum ada plugin terpasang.", "akses yang diminta", "dijeda — aktifkan untuk mencoba lagi", "nonaktif", "berjalan", "perlu Hop lebih baru", "Plugin tidak dapat berjalan. Periksa berkas atau coba lagi.", "nonaktifkan semua plugin", "berkas lokal", "tampilan", "tata letak panel", "baca pewaktu", "mulai dan hentikan pewaktu", "baca data sistem", "plugin: sesuaikan panel dan otomatisasi jeda pewaktu; semuanya awalnya nonaktif"]
        case .tr: values = ["eklentiler", "eklenti içe aktar", "kataloğu aç", "yükle", "etkinleştir", "devre dışı bırak", "kaldır", "izin ver ve etkinleştir", "iptal", "Yüklü eklenti yok.", "istenen erişim", "duraklatıldı — yeniden denemek için etkinleştir", "kapalı", "çalışıyor", "daha yeni Hop gerekli", "Eklenti başlatılamadı. Dosyayı kontrol edin veya yeniden deneyin.", "tüm eklentileri kapat", "yerel dosya", "görünüm", "panel düzeni", "zamanlayıcıyı oku", "zamanlayıcı başlat ve durdur", "sistem verilerini oku", "eklentiler: paneli özelleştirin ve molaları otomatikleştirin; hepsi başlangıçta kapalıdır"]
        case .pl: values = ["wtyczki", "importuj wtyczkę", "otwórz katalog", "zainstaluj", "włącz", "wyłącz", "usuń", "zezwól i włącz", "anuluj", "Brak zainstalowanych wtyczek.", "żądany dostęp", "wstrzymana — włącz, aby ponowić", "wyłączona", "działa", "wymaga nowszego Hop", "Nie można uruchomić wtyczki. Sprawdź plik lub spróbuj ponownie.", "wyłącz wszystkie wtyczki", "plik lokalny", "wygląd", "układ panelu", "odczyt timera", "uruchamianie i zatrzymywanie timerów", "odczyt danych systemu", "wtyczki: dostosuj panel i automatyzuj przerwy; początkowo wszystkie są wyłączone"]
        case .sr: values = ["додаци", "увези додатак", "отвори каталог", "инсталирај", "укључи", "искључи", "уклони", "дозволи и укључи", "откажи", "Нема инсталираних додатака.", "тражени приступ", "паузиран — укључи за нови покушај", "искључен", "ради", "потребан је новији Hop", "Додатак није покренут. Провери датотеку или покушај поново.", "искључи све додатке", "локална датотека", "изглед", "распоред панела", "читање тајмера", "покретање и заустављање тајмера", "читање системских података", "додаци: прилагоди панел и аутоматизуј паузе; сви су испрва искључени"]
        case .ar: values = ["الإضافات", "استيراد إضافة", "فتح الكتالوج", "تثبيت", "تفعيل", "تعطيل", "إزالة", "السماح والتفعيل", "إلغاء", "لا توجد إضافات مثبتة.", "الوصول المطلوب", "متوقفة — فعّل لإعادة المحاولة", "معطلة", "تعمل", "تتطلب Hop أحدث", "تعذر تشغيل الإضافة. تحقق من الملف أو أعد المحاولة.", "تعطيل كل الإضافات", "ملف محلي", "المظهر", "تخطيط اللوحة", "قراءة المؤقت", "بدء وإيقاف المؤقتات", "قراءة بيانات النظام", "الإضافات: خصّص اللوحة وأتمت فترات الراحة؛ كلها معطلة في البداية"]
        case .he: values = ["תוספים", "ייבוא תוסף", "פתיחת קטלוג", "התקנה", "הפעלה", "השבתה", "הסרה", "אישור והפעלה", "ביטול", "אין תוספים מותקנים.", "גישה מבוקשת", "מושהה — הפעל כדי לנסות שוב", "מושבת", "פועל", "נדרשת גרסת Hop חדשה יותר", "לא ניתן להפעיל את התוסף. בדוק את הקובץ או נסה שוב.", "השבתת כל התוספים", "קובץ מקומי", "מראה", "פריסת הלוח", "קריאת טיימר", "הפעלה ועצירה של טיימרים", "קריאת נתוני מערכת", "תוספים: התאמת הלוח והפסקות אוטומטיות; כולם מושבתים בתחילה"]
        case .fa: values = ["افزونه‌ها", "وارد کردن افزونه", "باز کردن فهرست", "نصب", "فعال کردن", "غیرفعال کردن", "حذف", "اجازه و فعال‌سازی", "انصراف", "افزونه‌ای نصب نشده است.", "دسترسی درخواستی", "متوقف — برای تلاش دوباره فعال کنید", "غیرفعال", "در حال اجرا", "به Hop جدیدتر نیاز دارد", "افزونه اجرا نشد. فایل را بررسی کنید یا دوباره تلاش کنید.", "غیرفعال کردن همهٔ افزونه‌ها", "فایل محلی", "ظاهر", "چیدمان پنل", "خواندن زمان‌سنج", "شروع و توقف زمان‌سنج‌ها", "خواندن داده‌های سیستم", "افزونه‌ها: پنل را تنظیم و استراحت را خودکار کنید؛ همه در ابتدا غیرفعال‌اند"]
        case .ur: values = ["پلگ ان", "پلگ ان درآمد کریں", "کیٹلاگ کھولیں", "انسٹال کریں", "فعال کریں", "غیر فعال کریں", "ہٹائیں", "اجازت دے کر فعال کریں", "منسوخ", "کوئی پلگ ان انسٹال نہیں۔", "درخواست کردہ رسائی", "رکا ہوا — دوبارہ کوشش کے لیے فعال کریں", "غیر فعال", "چل رہا ہے", "نیا Hop درکار ہے", "پلگ ان نہیں چل سکا۔ فائل چیک کریں یا دوبارہ کوشش کریں۔", "تمام پلگ ان بند کریں", "مقامی فائل", "ظاہری شکل", "پینل ترتیب", "ٹائمر پڑھیں", "ٹائمر شروع اور بند کریں", "سسٹم معلومات پڑھیں", "پلگ ان: پینل بدلیں اور وقفے خودکار بنائیں؛ ابتدا میں سب بند ہیں"]
        }
        return L10n.gluedPluginText(values[key.rawValue], language)
    }
    static func capability(_ value: String, _ lang: AppLanguage) -> String {
        let key: PluginText
        switch value { case "ui.theme": key = .appearance; case "ui.panel": key = .panel; case "timer.read": key = .timerRead; case "timer.control": key = .timerControl; case "system.read": key = .systemRead; default: return value }
        return text(key, lang)
    }
    private static func memoryError(_ lang: AppLanguage) -> String {
        switch lang {
        case .en: return "Plugins paused after reaching the memory limit. Enable a plugin to try again."
        case .ru: return "Плагины приостановлены: превышен лимит памяти. Включи нужный плагин для повтора."
        case .de: return "Plugins nach Erreichen des Speicherlimits pausiert. Zum Wiederholen ein Plugin aktivieren."
        case .es: return "Plugins en pausa por alcanzar el límite de memoria. Activa uno para reintentar."
        case .pt: return "Plugins em pausa por atingir o limite de memória. Ative um para tentar novamente."
        case .fr: return "Plugins suspendus après avoir atteint la limite de mémoire. Activez un plugin pour réessayer."
        case .it: return "Plugin in pausa per il limite di memoria. Attiva un plugin per riprovare."
        case .zh: return "插件因达到内存上限而暂停。启用插件可重试。"
        case .ja: return "メモリ上限に達したためプラグインを一時停止しました。有効にして再試行してください。"
        case .nl: return "Plugins gepauzeerd na het bereiken van de geheugenlimiet. Schakel een plugin in om opnieuw te proberen."
        case .ko: return "메모리 한도에 도달해 플러그인을 일시 중지했습니다. 플러그인을 켜서 다시 시도하세요."
        case .th: return "หยุดปลั๊กอินชั่วคราวเมื่อใช้หน่วยความจำถึงขีดจำกัด เปิดใช้ปลั๊กอินเพื่อลองใหม่"
        case .vi: return "Phần mở rộng tạm dừng do đạt giới hạn bộ nhớ. Bật một phần mở rộng để thử lại."
        case .hi: return "मेमोरी सीमा पूरी होने पर प्लगइन रोक दिए गए। फिर प्रयास के लिए प्लगइन चालू करें।"
        case .id: return "Plugin dijeda karena mencapai batas memori. Aktifkan plugin untuk mencoba lagi."
        case .tr: return "Bellek sınırına ulaşıldığı için eklentiler duraklatıldı. Yeniden denemek için bir eklentiyi etkinleştirin."
        case .pl: return "Wtyczki wstrzymane po osiągnięciu limitu pamięci. Włącz wtyczkę, aby ponowić próbę."
        case .sr: return "Додаци су паузирани због ограничења меморије. Укључи додатак за нови покушај."
        case .ar: return "أوقفت الإضافات بعد بلوغ حد الذاكرة. فعّل إضافة لإعادة المحاولة."
        case .he: return "התוספים הושהו לאחר הגעה למגבלת הזיכרון. הפעל תוסף כדי לנסות שוב."
        case .fa: return "افزونه‌ها با رسیدن به سقف حافظه متوقف شدند. برای تلاش دوباره افزونه‌ای را فعال کنید."
        case .ur: return "میموری کی حد پوری ہونے پر پلگ ان روک دیے گئے۔ دوبارہ کوشش کے لیے پلگ ان فعال کریں۔"
        }
    }
}
