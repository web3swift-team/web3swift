import XCTest
@testable import Web3Core

final class KeystoreDerivationLimitsTests: XCTestCase {
    func testStandardProfilesRemainAvailable() {
        let scrypt = KdfParamsV3(salt: "00", dklen: 32, n: 262_144, p: 1, r: 8)
        let pbkdf2 = KdfParamsV3(salt: "00", dklen: 32, c: 262_144, prf: "hmac-sha256")
        XCTAssertTrue(scrypt.permitsDerivation(using: "scrypt"))
        XCTAssertTrue(pbkdf2.permitsDerivation(using: "pbkdf2"))
    }

    func testRejectsInvalidLengthsAndUnboundedWork() {
        var params = KdfParamsV3(salt: "00", dklen: 32, n: 4096, p: 1, r: 6)
        params.dklen = 8
        XCTAssertFalse(params.permitsDerivation(using: "scrypt"))
        params.dklen = 32
        params.r = 0
        XCTAssertFalse(params.permitsDerivation(using: "scrypt"))
        params.r = Int.max
        XCTAssertFalse(params.permitsDerivation(using: "scrypt"))
        params.c = Int.max
        XCTAssertFalse(params.permitsDerivation(using: "pbkdf2"))
    }
}
