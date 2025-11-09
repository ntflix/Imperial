import Vapor

struct AuthentikAuth: FederatedServiceTokens {
    static let domainEnvKey: String = "AUTHENTIK_DOMAIN"  // Authentik base URL like https://authentik.example.com
    static let idEnvKey: String = "AUTHENTIK_CLIENT_ID"
    static let secretEnvKey: String = "AUTHENTIK_CLIENT_SECRET"
    let domain: String
    let clientID: String
    let clientSecret: String

    init() throws {
        guard let domain = Environment.get(AuthentikAuth.domainEnvKey) else {
            throw ImperialError.missingEnvVar(AuthentikAuth.domainEnvKey)
        }
        // Ensure domain does not have trailing slash for consistency
        self.domain = domain.trimmingCharacters(in: CharacterSet(charactersIn: "/"))

        guard let clientID = Environment.get(AuthentikAuth.idEnvKey) else {
            throw ImperialError.missingEnvVar(AuthentikAuth.idEnvKey)
        }
        self.clientID = clientID

        guard let clientSecret = Environment.get(AuthentikAuth.secretEnvKey) else {
            throw ImperialError.missingEnvVar(AuthentikAuth.secretEnvKey)
        }
        self.clientSecret = clientSecret
    }
}
