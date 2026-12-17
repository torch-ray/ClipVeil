import CryptoKit

/// Env Vault's crypto layer: Secure Enclave keys, key wrapping and the vault file format.
///
/// The vault itself lands in milestone M4.
public enum ClipVeilVault {
    /// Whether this Mac has a Secure Enclave that can hold vault keys.
    ///
    /// Apple silicon and Intel Macs with a T2 chip have one. Virtual machines, including most CI runners, don't.
    public static var isSecureEnclaveAvailable: Bool {
        SecureEnclave.isAvailable
    }
}
