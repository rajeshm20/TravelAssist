import CoreLocation

enum AppConstants {
    static let appGroupID = "group.com.rajeshmani.TravelAssistant"
    static let backgroundRefreshTaskID = "com.rajeshmani.TravelAssist.refresh"
    static let destinationRegionIdentifier = "destination-geofence"
    static let arrivalDistanceThresholdMeters: CLLocationDistance = 150
    static let fakeCallNotificationID = "travelassist.fakecall"

    static let tripProgressNotificationPrefix = "travelassist.trip.progress"
    static let fakeCallNotificationMessage = "Travel Assist trip alert: you have reached your destination."

    static let nextTripPromptCategoryID = "travelassist.nextTripPrompt"
    static let nextTripStartActionID = "travelassist.action.startNextTrip"
    static let nextTripNotNowActionID = "travelassist.action.notNow"

    static let pendingNextTripSeedKey = "trip.pending.next.session"

    static let settingICloudHistorySyncEnabledKey = "settings.icloud.history.sync.enabled"
    static let settingICloudGPXSyncEnabledKey = "settings.icloud.gpx.sync.enabled"
    static let settingICloudJourneyPlanSyncEnabledKey = "settings.icloud.journeyplan.sync.enabled"
    static let settingBackgroundMonitoringEnabledKey = "settings.location.background.enabled"
    static let settingSensitiveNotificationContentEnabledKey = "settings.notifications.sensitive_content.enabled"
    static let widgetSensitiveContentKey = "widget.sensitive_content.enabled"
}
