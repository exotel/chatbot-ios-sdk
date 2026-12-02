//
//  SessionStore.swift
//  CognoChatbot-iOS
//

import Foundation

// Saves chatbot and LiveChat session IDs across app launches when Constants.persistSession is on.
// Same keys as SDK 7.0.x, so an app upgrading from 7.0.x keeps its saved session.
enum SessionStore {
    static var defaults = UserDefaults.standard
    static let liveChatMaxAge: TimeInterval = 30 * 60

    static let userKey = "easychat_mobile_user_id"
    static let sessionKey = "easychat_mobile_session_id"
    static let liveChatKey = "easychat_mobile_livechat_session_id"
    static let liveChatTimeKey = "easychat_mobile_livechat_session_timestamp"

    static func restore(now: Date = Date()) {
        guard Constants.persistSession else { return }
        if Constants.mobileUserID.isEmpty {
            Constants.mobileUserID = defaults.string(forKey: userKey) ?? ""
        }
        if Constants.mobileChatbotSessionID.isEmpty {
            Constants.mobileChatbotSessionID = defaults.string(forKey: sessionKey) ?? ""
        }
        if Constants.mobileLiveChatSessionID.isEmpty {
            let saved = defaults.string(forKey: liveChatKey) ?? ""
            let savedAt = defaults.double(forKey: liveChatTimeKey)
            if !saved.isEmpty && savedAt > 0 {
                if now.timeIntervalSince1970 - savedAt <= liveChatMaxAge {
                    Constants.mobileLiveChatSessionID = saved
                } else {
                    clearLiveChat()
                }
            }
        }
    }

    static func saveUser() {
        guard Constants.persistSession else { return }
        defaults.set(Constants.mobileUserID, forKey: userKey)
    }

    static func saveSession() {
        guard Constants.persistSession else { return }
        defaults.set(Constants.mobileChatbotSessionID, forKey: sessionKey)
    }

    static func saveLiveChat(now: Date = Date()) {
        guard Constants.persistSession else { return }
        defaults.set(Constants.mobileLiveChatSessionID, forKey: liveChatKey)
        if Constants.mobileLiveChatSessionID.isEmpty {
            defaults.removeObject(forKey: liveChatTimeKey)
        } else {
            defaults.set(now.timeIntervalSince1970, forKey: liveChatTimeKey)
        }
    }

    static func clearSession() {
        guard Constants.persistSession else { return }
        defaults.set("", forKey: sessionKey)
        clearLiveChat()
    }

    static func clearLiveChat() {
        guard Constants.persistSession else { return }
        defaults.set("", forKey: liveChatKey)
        defaults.removeObject(forKey: liveChatTimeKey)
    }
}
