//
//  VoiceOver.swift
//  CoffeeBeansAnimationApp
//

import SwiftUI

/// Tells VoiceOver users about a change that others see. Does nothing when
/// VoiceOver is off.
@MainActor
enum VoiceOver {
    /// A `.high` announcement is not cut off by VoiceOver reading the button
    /// that was just tapped. A `.low` one waits for the current speech to end.
    static func announce(
        _ text: String,
        priority: AttributeScopes.AccessibilityAttributes.AnnouncementPriorityAttribute.AnnouncementPriority = .high
    ) {
        var announcement = AttributedString(text)
        // The app is in English, whatever the language of the iPhone.
        announcement.languageIdentifier = "en"
        announcement.accessibilitySpeechAnnouncementPriority = priority
        AccessibilityNotification.Announcement(announcement).post()
    }
}
