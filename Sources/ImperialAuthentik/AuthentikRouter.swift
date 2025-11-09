import Foundation
import Vapor

struct AuthentikRouter: FederatedServiceRouter {
    let baseURL: String
    let tokens: any FederatedServiceTokens
    let callbackCompletion: @Sendable (Request, String) async throws -> any AsyncResponseEncodable
    let scope: [String]
    let requiredScopes = ["openid"]
    let callbackURL: String
    let accessTokenURL: String
    let callbackHeaders = HTTPHeaders([("Content-Type", "application/x-www-form-urlencoded")])

    private func providerUrl(path: String) -> String {
        return self.baseURL.finished(with: "/") + path
    }

    init(
        callback: String,
        scope: [String],
        completion: @escaping @Sendable (Request, String) async throws -> some AsyncResponseEncodable
    ) throws {
        let auth = try AuthentikAuth()
        self.tokens = auth
        self.baseURL = "https://\(auth.domain)"
        self.accessTokenURL = baseURL.finished(with: "/") + "application/o/token/"
        self.callbackURL = callback
        self.callbackCompletion = completion
        self.scope = scope
    }

    func authURL(_ request: Request) throws -> String {
        let path = "application/o/authorize/"

        var params = [
            "response_type=code",
            "client_id=\(self.tokens.clientID)",
            "redirect_uri=\(self.callbackURL)",
        ]

        let allScopes = self.scope + self.requiredScopes
        let scopeString =
            allScopes.joined(separator: " ")
            .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        params.append("scope=\(scopeString)")

        return self.providerUrl(path: path + "?" + params.joined(separator: "&"))
    }

    func callbackBody(with code: String) -> any AsyncResponseEncodable {
        AuthentikCallbackBody(
            clientId: self.tokens.clientID,
            clientSecret: self.tokens.clientSecret,
            code: code,
            redirectURI: self.callbackURL,
        )
    }
}
