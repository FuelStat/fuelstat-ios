import Foundation

/// What `POST /auth/register` answered (FuelStat/fuelstat#141, #198, fuelstat-ios #89).
///
/// With a mail server the API answers `202 { "verificationRequired": true, "email": "…" }` without a token, the same
/// for a new and an existing address; the account only exists once the link in the mail is opened and the password
/// entered there. Without a mail server (self-hosted) it answers `201` with a token, as before.
public enum RegistrationAnswer: Equatable, Sendable {
    /// `201` with a token: the account exists and the app is signed in.
    case signedIn
    /// `202`: a mail with a link went out (or, for an existing address, a hint). No session.
    case confirmationPending(email: String?)

    /// Reads the body of a successful answer. Nil when it is neither form, which the caller treats as an
    /// invalid response.
    public static func classify(_ body: Data) -> RegistrationAnswer? {
        guard let object = try? JSONSerialization.jsonObject(with: body) as? [String: Any] else { return nil }
        if let token = object["token"] as? String, !token.isEmpty { return .signedIn }
        if object["verificationRequired"] as? Bool == true {
            let email = (object["email"] as? String).flatMap { $0.isEmpty ? nil : $0 }
            return .confirmationPending(email: email)
        }
        return nil
    }
}
