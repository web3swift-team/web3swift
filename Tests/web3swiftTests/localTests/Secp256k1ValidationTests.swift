import Foundation
import Web3Core
import XCTest

final class Secp256k1ValidationTests: XCTestCase {
    private let privateKey = Data(repeating: 0, count: 31) + Data([1])
    private let messageHash = Data(repeating: 0x42, count: 32)

    func testCombinesCompressedAndUncompressedKeys() throws {
        let generator = try XCTUnwrap(SECP256K1.privateToPublic(privateKey: privateKey, compressed: true))
        let twiceGenerator = try XCTUnwrap(SECP256K1.privateToPublic(privateKey: Data(repeating: 0, count: 31) + Data([2])))
        let expected = try XCTUnwrap(Data.fromHex("02f9308a019258c31049344f85f89d5229b531c845836f99b08601f113bce036f9"))

        XCTAssertEqual(SECP256K1.combineSerializedPublicKeys(keys: [generator, twiceGenerator], outputCompressed: true), expected)
        XCTAssertEqual(SECP256K1.combineSerializedPublicKeys(keys: [twiceGenerator, generator], outputCompressed: true), expected)
        XCTAssertEqual(SECP256K1.combineSerializedPublicKeys(keys: [generator]), SECP256K1.privateToPublic(privateKey: privateKey))
    }

    func testRejectsEmptyMalformedOrCancellingPublicKeys() throws {
        let generator = try XCTUnwrap(SECP256K1.privateToPublic(privateKey: privateKey, compressed: true))
        let opposite = Data([0x03]) + generator.dropFirst()
        let malformedKey = Data(repeating: 0, count: 33)

        XCTAssertNil(SECP256K1.combineSerializedPublicKeys(keys: []))
        XCTAssertNil(SECP256K1.combineSerializedPublicKeys(keys: [generator, malformedKey]))
        XCTAssertNil(SECP256K1.combineSerializedPublicKeys(keys: [generator, opposite]))
    }

    func testRecoversFromSignatureSliceWithSupportedRecoveryEncodings() throws {
        let signature = try XCTUnwrap(SECP256K1.signForRecovery(hash: messageHash, privateKey: privateKey).serializedSignature)
        let publicKey = try XCTUnwrap(SECP256K1.privateToPublic(privateKey: privateKey, compressed: true))
        let recoveryID = try XCTUnwrap(signature.last) - 27

        for offset in [UInt8(0), 27, 31, 35] {
            let encodedSignature = Data(signature.prefix(64)) + Data([offset + recoveryID])
            let framedSignature = Data([0, 0]) + encodedSignature
            let slice = framedSignature.dropFirst(2)
            XCTAssertEqual(slice.startIndex, 2)
            XCTAssertEqual(SECP256K1.recoverPublicKey(hash: messageHash, signature: slice, compressed: true), publicKey)
            let parts = try XCTUnwrap(SECP256K1.unmarshalSignature(signatureData: slice))
            XCTAssertEqual(parts.v, offset + recoveryID)
            XCTAssertEqual(parts.r, signature.prefix(32))
            XCTAssertEqual(parts.s, signature.dropFirst(32).prefix(32))
        }
    }

    func testRejectsInvalidSignatureLengthAndRecoveryEncoding() throws {
        let signature = try XCTUnwrap(SECP256K1.signForRecovery(hash: messageHash, privateKey: privateKey).serializedSignature)

        XCTAssertNil(SECP256K1.parseSignature(signature: signature.prefix(64)))
        XCTAssertNil(SECP256K1.parseSignature(signature: signature + Data([0])))
        let invalidSignature = Data(signature.prefix(64)) + Data([UInt8.max])
        XCTAssertNil(SECP256K1.parseSignature(signature: invalidSignature))
        XCTAssertNil(SECP256K1.recoverPublicKey(hash: messageHash, signature: invalidSignature))
    }
}
