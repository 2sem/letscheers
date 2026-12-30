//
//  AnalyticsManager.swift
//  letscheers
//
//  Copyright © 2026 leesam. All rights reserved.
//

import Foundation
import FirebaseAnalytics

/// Centralized, privacy-safe Firebase Analytics logger for core funnel events.
/// Schema documented in `docs/analytics-schema.md`.
///
/// Never logs toast text, raw search queries, or user-identifying values.
enum AppAnalytics {

    // MARK: - Closed Parameter Enums

    enum SearchScreen: String {
        case home
        case categoryList = "category_list"
    }

    enum DetailSource: String {
        case todayCard = "today_card"
        case homeSearch = "home_search"
        case categoryList = "category_list"
        case favorites
        case randomSheet = "random_sheet"
    }

    enum RandomSource: String {
        case homeHero = "home_hero"
        case searchEmpty = "search_empty"
        case categoryToolbar = "category_toolbar"
        case homeCapsule = "home_capsule"
    }

    enum RandomPoolType: String {
        case all
        case category

        init(_ pool: RandomPool) {
            switch pool {
            case .all: self = .all
            case .category: self = .category
            }
        }
    }

    enum AdPromptAction: String {
        case accept
        case decline
    }

    enum ActionSource: String {
        case categoryList = "category_list"
        case homeSearch = "home_search"
        case detail
        case randomSheet = "random_sheet"
        case favorites
        case homeToolbar = "home_toolbar"
    }

    enum ShareFormat: String {
        case card
        case text
        case appLink = "app_link"
    }

    // MARK: - Events

    static func logCategoryOpen(name: String, toastCount: Int) {
        Analytics.logEvent("category_open", parameters: [
            "category_name": name,
            "toast_count": toastCount,
        ])
    }

    static func logSearchPerformed(screen: SearchScreen, resultCount: Int) {
        Analytics.logEvent("search_performed", parameters: [
            "screen": screen.rawValue,
            "has_results": resultCount > 0 ? 1 : 0,
            "result_count": resultCount,
        ])
    }

    static func logToastDetailOpen(toast: Toast, source: DetailSource) {
        Analytics.logEvent("toast_detail_open", parameters: [
            "source": source.rawValue,
            "toast_no": Int(toast.no),
            "category_name": toast.category?.name ?? "unknown",
        ])
    }

    static func logRandomToastStart(pool: RandomPool, source: RandomSource) {
        Analytics.logEvent("random_toast_start", parameters: [
            "pool": RandomPoolType(pool).rawValue,
            "source": source.rawValue,
        ])
    }

    static func logRandomAdPromptAction(_ action: AdPromptAction, pool: RandomPool) {
        Analytics.logEvent("random_ad_prompt_action", parameters: [
            "action": action.rawValue,
            "pool": RandomPoolType(pool).rawValue,
        ])
    }

    static func logRandomToastReroll(pool: RandomPool) {
        Analytics.logEvent("random_toast_reroll", parameters: [
            "pool": RandomPoolType(pool).rawValue,
        ])
    }

    static func logFavoriteToggle(isFavorite: Bool, toast: Toast, source: ActionSource) {
        Analytics.logEvent("favorite_toggle", parameters: [
            "action": isFavorite ? "add" : "remove",
            "source": source.rawValue,
            "toast_no": Int(toast.no),
            "category_name": toast.category?.name ?? "unknown",
        ])
    }

    static func logToastCopy(toast: Toast, source: ActionSource) {
        Analytics.logEvent("toast_copy", parameters: [
            "source": source.rawValue,
            "toast_no": Int(toast.no),
            "category_name": toast.category?.name ?? "unknown",
        ])
    }

    static func logToastShare(format: ShareFormat, source: ActionSource, toast: Toast? = nil) {
        var params: [String: Any] = [
            "format": format.rawValue,
            "source": source.rawValue,
        ]
        if let toast {
            params["toast_no"] = Int(toast.no)
        }
        Analytics.logEvent("toast_share", parameters: params)
    }

    static func logReviewPromptRequested(launchCount: Int) {
        Analytics.logEvent("review_prompt_requested", parameters: [
            "launch_count": launchCount,
        ])
    }
}
