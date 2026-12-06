//
//  EtherscanTransactionChecker.swift
//  Created by albertopeam on 28/12/22.
//

import Foundation

public struct EtherscanTransactionChecker: TransactionChecker {
    private let urlSession: URLSessionProxy
    private let apiKey: String
    private let successRange = 200..<300

    public init(urlSession: URLSession, apiKey: String) {
        self.urlSession = URLSessionProxyImplementation(urlSession: urlSession)
        self.apiKey = apiKey
    }

    internal init(urlSession: URLSessionProxy, apiKey: String) {
        self.urlSession = urlSession
        self.apiKey = apiKey
    }

    public func hasTransactions(ethereumAddress: EthereumAddress) async throws -> Bool {
        let endpoint = "https://api.etherscan.io/v2/api"
        guard var components = URLComponents(string: endpoint) else {
            throw EtherscanTransactionCheckerError.invalidUrl(url: endpoint)
        }
        components.queryItems = [
            URLQueryItem(name: "chainid", value: "1"),
            URLQueryItem(name: "module", value: "account"),
            URLQueryItem(name: "action", value: "txlist"),
            URLQueryItem(name: "address", value: ethereumAddress.address),
            URLQueryItem(name: "startblock", value: "0"),
            URLQueryItem(name: "page", value: "1"),
            URLQueryItem(name: "offset", value: "1"),
            URLQueryItem(name: "sort", value: "asc"),
            URLQueryItem(name: "apikey", value: apiKey)
        ]
        components.percentEncodedQuery = components.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        guard let url = components.url else {
            throw EtherscanTransactionCheckerError.invalidUrl(url: endpoint)
        }
        let result: (Data, URLResponse)
        do {
            result = try await urlSession.data(for: URLRequest(url: url))
        } catch is CancellationError {
            throw CancellationError()
        } catch let error as URLError {
            // Foundation can attach the full request URL, including the API key, to userInfo.
            throw URLError(error.code)
        } catch {
            throw URLError(.unknown)
        }
        if let httpResponse = result.1 as? HTTPURLResponse, !successRange.contains(httpResponse.statusCode) {
            throw EtherscanTransactionCheckerError.network(statusCode: httpResponse.statusCode)
        }
        let response = try JSONDecoder().decode(Response.self, from: result.0)
        if let transactions = response.transactions {
            guard response.status == "1" || (response.status == "0" && transactions.isEmpty && response.message == "No transactions found") else {
                throw EtherscanTransactionCheckerError.api(message: redacted(response.message))
            }
            return !transactions.isEmpty
        }
        let message = response.errorMessage ?? response.message
        throw EtherscanTransactionCheckerError.api(message: redacted(message))
    }

    private func redacted(_ message: String) -> String {
        apiKey.isEmpty ? message : message.replacingOccurrences(of: apiKey, with: "[REDACTED]")
    }
}

extension EtherscanTransactionChecker {
    struct Response: Decodable {
        let status: String
        let message: String
        let transactions: [Transaction]?
        let errorMessage: String?

        enum CodingKeys: String, CodingKey { case status, message, result }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            status = try container.decode(String.self, forKey: .status)
            message = try container.decode(String.self, forKey: .message)
            transactions = try? container.decode([Transaction].self, forKey: .result)
            errorMessage = try? container.decode(String.self, forKey: .result)
            if transactions == nil && errorMessage == nil {
                throw DecodingError.dataCorruptedError(forKey: .result, in: container, debugDescription: "Invalid Etherscan result")
            }
        }
    }
    struct Transaction: Decodable {}
}

public enum EtherscanTransactionCheckerError: LocalizedError, Equatable {
    case invalidUrl(url: String)
    case network(statusCode: Int)
    case api(message: String)

    public var errorDescription: String? {
        switch self {
        case let .invalidUrl(url):
            return "Couldn't create URL(string: \(url))"
        case let .api(message):
            return "Etherscan API error: \(message)"
        case let .network(statusCode):
            return "Network error, statusCode: \(statusCode)"
        }
    }
}

internal protocol URLSessionProxy {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

internal struct URLSessionProxyImplementation: URLSessionProxy {
    let urlSession: URLSession

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        try await urlSession.data(for: request)
    }
}
