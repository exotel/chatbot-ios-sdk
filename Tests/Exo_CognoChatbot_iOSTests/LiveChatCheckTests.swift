import XCTest
@testable import Exo_CognoChatbot_iOS

/// Test-only transport stub for URLSession.shared. The body mirrors the server's
/// CheckLiveChatSessionAPI reply: {"status": 440} when expired, {"status": 200} otherwise.
final class StubURLProtocol: URLProtocol {
    static var status: Int?            // server's JSON "status"; nil = transport error
    static var requests: [URLRequest] = []
    static var onRequest: (() -> Void)?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        StubURLProtocol.requests.append(request)
        StubURLProtocol.onRequest?()
        guard let status = StubURLProtocol.status else {
            client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
            return
        }
        let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data("{\"status\": \(status)}".utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

final class LiveChatCheckTests: XCTestCase {
    private let suite = "LiveChatCheckTests"
    private var sdk: ChatbotSDK!

    override func setUp() {
        super.setUp()
        URLProtocol.registerClass(StubURLProtocol.self)
        StubURLProtocol.status = nil
        StubURLProtocol.requests = []
        StubURLProtocol.onRequest = nil
        UserDefaults().removePersistentDomain(forName: suite)
        SessionStore.defaults = UserDefaults(suiteName: suite)!
        Constants.botUrl = "https://bot.example.com"
        Constants.mobileLiveChatSessionID = ""
        Constants.isLiveChatExpiredOnResume = false
        Constants.persistSession = false
        sdk = ChatbotSDK()
    }

    override func tearDown() {
        URLProtocol.unregisterClass(StubURLProtocol.self)
        Constants.persistSession = false
        SessionStore.defaults = .standard
        super.tearDown()
    }

    private func check() {
        let done = expectation(description: "completion")
        sdk.verifyLiveChatSessionID {
            XCTAssertTrue(Thread.isMainThread)
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
    }

    func testNoLiveChatIdCompletesWithoutRequest() {
        check()
        XCTAssertTrue(StubURLProtocol.requests.isEmpty)
    }

    func testExpiredLiveChatIsClearedAndFlagged() {
        Constants.persistSession = true
        Constants.mobileLiveChatSessionID = "lc1"
        SessionStore.saveLiveChat()
        StubURLProtocol.status = 440
        check()
        XCTAssertEqual(StubURLProtocol.requests.first?.url?.absoluteString,
                       "https://bot.example.com/livechat/get-livechat-session-expire/")
        XCTAssertEqual(Constants.mobileLiveChatSessionID, "")
        XCTAssertTrue(Constants.isLiveChatExpiredOnResume)
        XCTAssertEqual(SessionStore.defaults.string(forKey: "easychat_mobile_livechat_session_id"), "")
    }

    func testActiveLiveChatIsKept() {
        Constants.mobileLiveChatSessionID = "lc1"
        StubURLProtocol.status = 200
        check()
        XCTAssertEqual(Constants.mobileLiveChatSessionID, "lc1")
        XCTAssertFalse(Constants.isLiveChatExpiredOnResume)
    }

    func testNetworkErrorStillCompletes() {
        Constants.mobileLiveChatSessionID = "lc1"
        StubURLProtocol.status = nil
        check()
        XCTAssertEqual(Constants.mobileLiveChatSessionID, "lc1")
    }

    func testViewControllerSignatureStillChecks() {
        Constants.mobileLiveChatSessionID = "lc1"
        StubURLProtocol.status = 200
        let sent = expectation(description: "request sent")
        StubURLProtocol.onRequest = { sent.fulfill() }
        sdk.verifyLiveChatSessionID(viewController: UIViewController())
        wait(for: [sent], timeout: 5)
    }
}
