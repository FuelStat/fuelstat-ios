import Foundation
import Testing
@testable import FuelstatCore

struct RegistrationTests {
    private func data(_ json: String) -> Data { Data(json.utf8) }

    @Test func tokenMeansSignedIn() {
        #expect(RegistrationAnswer.classify(data(#"{"token":"abc","user":{"id":"1"}}"#)) == .signedIn)
    }

    @Test func verificationRequiredWithoutTokenMeansPending() {
        #expect(RegistrationAnswer.classify(data(#"{"verificationRequired":true,"email":"a@b.de"}"#))
                == .confirmationPending(email: "a@b.de"))
        #expect(RegistrationAnswer.classify(data(#"{"verificationRequired":true}"#)) == .confirmationPending(email: nil))
        #expect(RegistrationAnswer.classify(data(#"{"verificationRequired":true,"email":""}"#))
                == .confirmationPending(email: nil))
    }

    @Test func aTokenWinsOverTheFlag() {
        // Old servers may send both; a token always means a session.
        #expect(RegistrationAnswer.classify(data(#"{"token":"abc","verificationRequired":true}"#)) == .signedIn)
    }

    @Test func anythingElseIsInvalid() {
        #expect(RegistrationAnswer.classify(data(#"{"verificationRequired":false}"#)) == nil)
        #expect(RegistrationAnswer.classify(data(#"{"token":""}"#)) == nil)
        #expect(RegistrationAnswer.classify(data("[]")) == nil)
        #expect(RegistrationAnswer.classify(data("kein json")) == nil)
    }
}
