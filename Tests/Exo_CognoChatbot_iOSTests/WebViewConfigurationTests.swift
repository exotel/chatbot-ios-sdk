import XCTest
import WebKit
@testable import Exo_CognoChatbot_iOS

final class WebViewConfigurationTests: XCTestCase {
    private var sdk: ChatbotSDK!

    private let savedSession = "5bc35dfc-a830-40f7-8305-e5a797ec49dd"  // session IDs are UUIDs

    override func setUp() {
        super.setUp()
        Constants.mobileUserID = ""
        Constants.mobileChatbotSessionID = savedSession
        Constants.persistSession = false
        sdk = ChatbotSDK()
    }

    override func tearDown() {
        Constants.persistSession = false
        super.tearDown()
    }

    func testCookieInjectedWhenPersistOnAndSessionSaved() {
        Constants.persistSession = true
        let scripts = sdk.webViewConfiguration().userContentController.userScripts
        XCTAssertEqual(scripts.count, 1)
        XCTAssertTrue(scripts[0].source.contains("easychat_prev_session_id=\(savedSession);"))
        XCTAssertEqual(scripts[0].injectionTime, .atDocumentStart)
    }

    func testNoCookieWhenPersistOff() {
        XCTAssertTrue(sdk.webViewConfiguration().userContentController.userScripts.isEmpty)
    }

    // The session ID is placed inside a JS string; anything that is not a UUID could break out of it.
    func testNoCookieForNonUUIDSession() {
        Constants.persistSession = true
        Constants.mobileChatbotSessionID = "x';alert(1);'"
        XCTAssertTrue(sdk.webViewConfiguration().userContentController.userScripts.isEmpty)
    }

    // Posts setChatbotUserId exactly as the 7.0.x widget does (theme3.js set_easychat_user_id_cookie).
    func testWidgetCanSendUserIdToSDK() {
        let webView = WKWebView(frame: .zero, configuration: sdk.webViewConfiguration())
        webView.loadHTMLString(
            "<script>webkit.messageHandlers.setChatbotUserId.postMessage({\"mobile_user_id\": \"u7\"});</script>",
            baseURL: URL(string: "https://bot.example.com"))
        let received = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in Constants.mobileUserID == "u7" }, object: nil)
        wait(for: [received], timeout: 15)
    }
}
