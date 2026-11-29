import Foundation
import Web3Core
import XCTest

final class Secp256k1Tests: XCTestCase {
    func testPublicKeyAndRecoverableSignature() throws {
        let privateKey = Data(repeating: 0, count: 31) + Data([1])
        let hash = Data(repeating: 0, count: 32)
        let expectedPublicKey = try XCTUnwrap(Data.fromHex("0279be667ef9dcbbac55a06295ce870b07029bfcdb2dce28d959f2815b16f81798"))

        XCTAssertFalse(SECP256K1.verifyPrivateKey(privateKey: Data(repeating: 0, count: 32)))
        XCTAssertTrue(SECP256K1.verifyPrivateKey(privateKey: privateKey))
        XCTAssertEqual(SECP256K1.privateToPublic(privateKey: privateKey, compressed: true), expectedPublicKey)
        let signature = try XCTUnwrap(SECP256K1.signForRecovery(hash: hash, privateKey: privateKey).serializedSignature)
        XCTAssertEqual(SECP256K1.recoverPublicKey(hash: hash, signature: signature, compressed: true), expectedPublicKey)
    }

    func testMnemonicDerivesKnownEthereumAddress() throws {
        let mnemonic = "resource beyond merit enemy foot piece reveal eagle nothing luggage goose spot"
        let keystore = try XCTUnwrap(BIP32Keystore(mnemonics: mnemonic, password: "", mnemonicsPassword: ""))
        XCTAssertEqual(keystore.addresses?.first?.address, "0xdc69CBFE39c46B104875DF9602dFdCDB9b862a16")
    }
}
