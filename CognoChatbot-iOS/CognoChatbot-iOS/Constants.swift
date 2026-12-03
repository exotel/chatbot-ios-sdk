//
//  Constants.swift
//  CognoChatbot-iOS
//

import Foundation

public class Constants {
    
    public static var botUrl = ""
    public static var botId = ""
    public static var accessToken = ""
    public static var isTokenVerify = false
    public static let tokenVerificationUrl = "/chat/verify-access-token/"
    public static let livechatSessionIDVerificationUrl = "/livechat/get-livechat-session-expire/"
    public static var mobileUserID = ""
    public static var mobileChatbotSessionID = ""
    public static var mobileLiveChatSessionID = ""
    public static var chatbotSelectedLanguage = "en"
    public static var customParams = ""
    public static var campaignLinkQueryId: Int? = nil
    public static var hideWelcomeMessageAtStart: Bool? = nil
    /// Optional customer ID sent as `&customerID=` (only when set).
    public static var customerID = ""
    /// Keep chatbot/LiveChat sessions across app launches (SDK 7.0.x behaviour). Off by default.
    public static var persistSession = false
    /// Set and cleared by the SDK (a saved LiveChat expired while the app was closed); apps should not change it.
    /// Public only because SDK 7.0.x made it public.
    public static var isLiveChatExpiredOnResume = false
}
