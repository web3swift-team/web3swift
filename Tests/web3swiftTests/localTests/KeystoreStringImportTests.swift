import Foundation
import Web3Core
import XCTest

final class KeystoreStringImportTests: XCTestCase {
    func testV3StringImportMatchesData() throws {
        let original = try XCTUnwrap(EthereumKeystoreV3(password: "test"))
        original.keystoreParams?.id = "MixedCase-ID"
        let data = try XCTUnwrap(original.serialize())
        let binary = try XCTUnwrap(EthereumKeystoreV3(data))
        let restored = try XCTUnwrap(EthereumKeystoreV3(String(decoding: data, as: UTF8.self)))
        XCTAssertEqual(restored.keystoreParams?.id, "MixedCase-ID")
        XCTAssertEqual(restored.addresses, binary.addresses)
        let account = try XCTUnwrap(original.addresses?.first)
        let key = try restored.UNSAFE_getPrivateKeyData(password: "test", account: account)
        XCTAssertTrue(key == (try original.UNSAFE_getPrivateKeyData(password: "test", account: account)))
        XCTAssertThrowsError(try restored.UNSAFE_getPrivateKeyData(password: "wrong", account: account))
    }

    func testHDStringImportPreservesPathsAndAccounts() throws {
        let original = try XCTUnwrap(BIP32Keystore(seed: Data(repeating: 1, count: 32), password: "test", prefixPath: "m/44'/60'/0'/0"))
        original.keystoreParams?.id = "MixedCase-HD"
        let data = try XCTUnwrap(original.serialize())
        let binary = try XCTUnwrap(BIP32Keystore(data))
        let restored = try XCTUnwrap(BIP32Keystore(String(decoding: data, as: UTF8.self)))
        XCTAssertEqual(restored.keystoreParams?.id, "MixedCase-HD")
        XCTAssertEqual(restored.rootPrefix, original.rootPrefix)
        XCTAssertEqual(restored.addressStorage.paths, binary.addressStorage.paths)
        XCTAssertEqual(restored.addresses, original.addresses)
        let account = try XCTUnwrap(original.addresses?.first)
        let key = try restored.UNSAFE_getPrivateKeyData(password: "test", account: account)
        XCTAssertTrue(key == (try original.UNSAFE_getPrivateKeyData(password: "test", account: account)))
    }

    func testMalformedJSONIsRejected() {
        XCTAssertNil(EthereumKeystoreV3("{"))
        XCTAssertNil(BIP32Keystore("{"))
    }
}
