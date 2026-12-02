import XCTest
@testable import Exo_CognoChatbot_iOS

/// Golden URLs: each case is the exact URL an existing SDK line sends today.
final class ChatbotURLTests: XCTestCase {

    override func setUp() {
        super.setUp()
        Constants.botUrl = "https://bot.example.com"
        Constants.botId = "7"
        Constants.mobileChatbotSessionID = "s1"
        Constants.mobileLiveChatSessionID = ""
        Constants.mobileUserID = ""
        Constants.chatbotSelectedLanguage = "en"
        Constants.customParams = ""
        Constants.customerID = ""
        Constants.campaignLinkQueryId = nil
        Constants.hideWelcomeMessageAtStart = nil
        Constants.persistSession = false
        Constants.isLiveChatExpiredOnResume = false
    }

    private let base = "https://bot.example.com/chat/index/?id=7&channel=iOS"

    func testDefaultMatchesSDK801() {
        XCTAssertEqual(ChatbotSDK.chatbotIndexURL()?.absoluteString,
                       base + "&mobile_session_id=s1&livechat_session_id=&selected_language=en")
    }

    func testCustomerIDMatchesCustomForkURL() {
        Constants.customerID = "C42"
        Constants.customParams = "a=1"
        XCTAssertEqual(ChatbotSDK.chatbotIndexURL()?.absoluteString,
                       base + "&mobile_session_id=s1&livechat_session_id=&selected_language=en&customerID=C42&a=1")
    }

    func testCustomerIDAndUserIDAreURLEncoded() {
        Constants.customerID = "A&B c"
        Constants.mobileUserID = "u=1#x"
        XCTAssertEqual(ChatbotSDK.chatbotIndexURL()?.absoluteString,
                       base + "&mobile_session_id=s1&mobile_user_id=u%3D1%23x&livechat_session_id=&selected_language=en&customerID=A%26B%20c")
    }

    // 7.0.x params; mobile_session_id is also sent but the 7.0.x widget never reads it from the URL.
    func testUserIDAndExpiredForPersistedSessions() {
        Constants.persistSession = true
        Constants.mobileUserID = "u9"
        Constants.isLiveChatExpiredOnResume = true
        XCTAssertEqual(ChatbotSDK.chatbotIndexURL()?.absoluteString,
                       base + "&mobile_session_id=s1&mobile_user_id=u9&livechat_session_id=&selected_language=en&livechat_expired=true")
    }

    func testExpiredOmittedWhenPersistOff() {
        Constants.isLiveChatExpiredOnResume = true
        XCTAssertFalse(ChatbotSDK.chatbotIndexURL()!.absoluteString.contains("livechat_expired"))
    }

    func testOptionalParamsKeepSDK801Order() {
        Constants.campaignLinkQueryId = 5
        Constants.hideWelcomeMessageAtStart = true
        Constants.customParams = "&x=2"
        XCTAssertEqual(ChatbotSDK.chatbotIndexURL()?.absoluteString,
                       base + "&mobile_session_id=s1&livechat_session_id=&selected_language=en&campaign_link_query_id=5&hide_welcome_message_at_start=true&x=2")
    }
}
