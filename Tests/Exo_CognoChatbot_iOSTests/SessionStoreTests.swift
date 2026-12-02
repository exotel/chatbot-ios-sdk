import XCTest
@testable import Exo_CognoChatbot_iOS

final class SessionStoreTests: XCTestCase {
    private let suite = "SessionStoreTests"

    override func setUp() {
        super.setUp()
        UserDefaults().removePersistentDomain(forName: suite)
        SessionStore.defaults = UserDefaults(suiteName: suite)!
        Constants.persistSession = true
        Constants.mobileUserID = ""
        Constants.mobileChatbotSessionID = ""
        Constants.mobileLiveChatSessionID = ""
    }

    override func tearDown() {
        Constants.persistSession = false
        SessionStore.defaults = .standard
        super.tearDown()
    }

    func testRoundTripWhenOn() {
        Constants.mobileUserID = "u1"; SessionStore.saveUser()
        Constants.mobileChatbotSessionID = "s1"; SessionStore.saveSession()
        Constants.mobileUserID = ""; Constants.mobileChatbotSessionID = ""
        SessionStore.restore()
        XCTAssertEqual(Constants.mobileUserID, "u1")
        XCTAssertEqual(Constants.mobileChatbotSessionID, "s1")
        XCTAssertEqual(SessionStore.defaults.string(forKey: "easychat_mobile_session_id"), "s1")
    }

    func testNoOpWhenOff() {
        Constants.persistSession = false
        Constants.mobileChatbotSessionID = "s1"; SessionStore.saveSession()
        XCTAssertNil(SessionStore.defaults.string(forKey: "easychat_mobile_session_id"))
        SessionStore.defaults.set("old", forKey: "easychat_mobile_session_id")
        Constants.mobileChatbotSessionID = ""
        SessionStore.restore()
        XCTAssertEqual(Constants.mobileChatbotSessionID, "")
    }

    func testLiveChatKeptFor30Minutes() {
        let t0 = Date(timeIntervalSince1970: 1_000_000)
        Constants.mobileLiveChatSessionID = "lc1"; SessionStore.saveLiveChat(now: t0)
        Constants.mobileLiveChatSessionID = ""
        SessionStore.restore(now: t0.addingTimeInterval(29 * 60))
        XCTAssertEqual(Constants.mobileLiveChatSessionID, "lc1")
    }

    func testLiveChatDroppedAfter30Minutes() {
        let t0 = Date(timeIntervalSince1970: 1_000_000)
        Constants.mobileLiveChatSessionID = "lc1"; SessionStore.saveLiveChat(now: t0)
        Constants.mobileLiveChatSessionID = ""
        SessionStore.restore(now: t0.addingTimeInterval(31 * 60))
        XCTAssertEqual(Constants.mobileLiveChatSessionID, "")
        XCTAssertEqual(SessionStore.defaults.string(forKey: "easychat_mobile_livechat_session_id"), "")
    }

    func testClearSessionAlsoClearsLiveChat() {
        Constants.mobileChatbotSessionID = "s1"; SessionStore.saveSession()
        Constants.mobileLiveChatSessionID = "lc1"; SessionStore.saveLiveChat()
        SessionStore.clearSession()
        XCTAssertEqual(SessionStore.defaults.string(forKey: "easychat_mobile_session_id"), "")
        XCTAssertEqual(SessionStore.defaults.string(forKey: "easychat_mobile_livechat_session_id"), "")
        XCTAssertNil(SessionStore.defaults.object(forKey: "easychat_mobile_livechat_session_timestamp"))
    }
}
