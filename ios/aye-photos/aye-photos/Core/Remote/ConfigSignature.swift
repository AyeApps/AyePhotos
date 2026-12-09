import CryptoKit
import Foundation

/// Firma Ed25519 de la configuración remota.
nonisolated enum ConfigSignature {
    /// Bytes canónicos: el JSON sin el campo `signature`, claves ordenadas, sin espacios y sin escapar `/`.
    /// El servidor debe firmar exactamente estos bytes.
    static func canonicalBytes(of json: Data) -> Data? {
        guard var object = (try? JSONSerialization.jsonObject(with: json)) as? [String: Any] else { return nil }
        object.removeValue(forKey: "signature")
        return try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys, .withoutEscapingSlashes])
    }

    /// `publicKeys`: llaves públicas crudas (32 bytes) por `key_id`. Sin llaves nada es válido.
    static func isValid(json: Data, publicKeys: [String: Data]) -> Bool {
        guard let object = (try? JSONSerialization.jsonObject(with: json)) as? [String: Any],
              let signatureObject = object["signature"] as? [String: Any],
              (signatureObject["alg"] as? String)?.lowercased() == "ed25519",
              let keyId = signatureObject["key_id"] as? String,
              let value = signatureObject["value"] as? String,
              let signature = Data(base64Encoded: value),
              let keyData = publicKeys[keyId],
              let key = try? Curve25519.Signing.PublicKey(rawRepresentation: keyData),
              let bytes = canonicalBytes(of: json) else { return false }
        return key.isValidSignature(signature, for: bytes)
    }
}
