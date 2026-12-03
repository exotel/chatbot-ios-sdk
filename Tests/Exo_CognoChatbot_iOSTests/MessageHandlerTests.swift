import XCTest
@testable import Exo_CognoChatbot_iOS

final class MessageHandlerTests: XCTestCase {
    private let suite = "MessageHandlerTests"
    private var sdk: ChatbotSDK!

    override func setUp() {
        super.setUp()
        UserDefaults().removePersistentDomain(forName: suite)
        SessionStore.defaults = UserDefaults(suiteName: suite)!
        Constants.botUrl = "https://bot.example.com"
        Constants.botId = "7"
        Constants.mobileUserID = ""
        Constants.mobileChatbotSessionID = ""
        Constants.mobileLiveChatSessionID = ""
        Constants.persistSession = false
        sdk = ChatbotSDK()
    }

    override func tearDown() {
        Constants.chatbotSelectedLanguage = "en"
        Constants.persistSession = false
        SessionStore.defaults = .standard
        super.tearDown()
    }

    func testSetChatbotUserIdStoresAndPersistsWhenOn() {
        Constants.persistSession = true
        sdk.handleMessage(name: "setChatbotUserId", body: ["mobile_user_id": "u9"])
        XCTAssertEqual(Constants.mobileUserID, "u9")
        XCTAssertEqual(SessionStore.defaults.string(forKey: "easychat_mobile_user_id"), "u9")
    }

    func testMalformedUserIdMessageIsIgnored() {
        Constants.mobileUserID = "keep"
        sdk.handleMessage(name: "setChatbotUserId", body: "not a dictionary")
        sdk.handleMessage(name: "setChatbotUserId", body: ["mobile_user_id": 123])
        XCTAssertEqual(Constants.mobileUserID, "keep")
    }

    // A widget that sends a non-string value (null, a number) must not crash the app.
    func testMalformedMessagesAreIgnored() {
        Constants.mobileChatbotSessionID = "s0"
        Constants.mobileLiveChatSessionID = "lc0"
        Constants.chatbotSelectedLanguage = "ar"
        let wrongTypes: [String: Any] = ["mobile_session_id": 1, "livechat_session_id": NSNull(),
                                         "selected_language": 2, "message_to_be_spoken": 3]
        for name in ["setChatbotSessionID", "setLiveChatSessionID", "setSelectedLanguage", "textToVoice"] {
            sdk.handleMessage(name: name, body: "not a dictionary")
            sdk.handleMessage(name: name, body: wrongTypes)
        }
        XCTAssertEqual(Constants.mobileChatbotSessionID, "s0")
        XCTAssertEqual(Constants.mobileLiveChatSessionID, "lc0")
        XCTAssertEqual(Constants.chatbotSelectedLanguage, "ar")
    }

    func testSetChatbotSessionIDNotPersistedWhenOff() {
        sdk.handleMessage(name: "setChatbotSessionID", body: ["mobile_session_id": "s1"])
        XCTAssertEqual(Constants.mobileChatbotSessionID, "s1")
        XCTAssertNil(SessionStore.defaults.string(forKey: "easychat_mobile_session_id"))
    }

    func testSetLiveChatSessionIDPersistedWhenOn() {
        Constants.persistSession = true
        sdk.handleMessage(name: "setLiveChatSessionID", body: ["livechat_session_id": "lc1"])
        XCTAssertEqual(Constants.mobileLiveChatSessionID, "lc1")
        XCTAssertEqual(SessionStore.defaults.string(forKey: "easychat_mobile_livechat_session_id"), "lc1")
        XCTAssertNotNil(SessionStore.defaults.object(forKey: "easychat_mobile_livechat_session_timestamp"))
    }

    func testReloadKeepsSessionWhenOff() {
        Constants.mobileChatbotSessionID = "s1"
        Constants.mobileLiveChatSessionID = "lc1"
        sdk.handleMessage(name: "reloadChatbot", body: "reload_chatbot")
        XCTAssertEqual(Constants.mobileChatbotSessionID, "s1")   // 8.0.1 behaviour
        XCTAssertEqual(Constants.mobileLiveChatSessionID, "")
    }

    func testReloadClearsSavedSessionWhenOn() {
        Constants.persistSession = true
        sdk.handleMessage(name: "setChatbotSessionID", body: ["mobile_session_id": "s1"])
        sdk.handleMessage(name: "reloadChatbot", body: "reload_chatbot")
        XCTAssertEqual(Constants.mobileChatbotSessionID, "")      // 7.0.x behaviour
        XCTAssertEqual(SessionStore.defaults.string(forKey: "easychat_mobile_session_id"), "")
    }
}
