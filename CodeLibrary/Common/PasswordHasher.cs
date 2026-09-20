using System;
using System.Security.Cryptography;

namespace GearGuruWeb.Common
{
    /// <summary>
    /// Password hashing built entirely on .NET Framework's own
    /// System.Security.Cryptography (PBKDF2 / Rfc2898DeriveBytes) - no
    /// third-party NuGet package required, so there is nothing to restore,
    /// version-match, or conflict with. A random 128-bit salt and a 100,000
    /// iteration count are stored alongside the derived key in the returned
    /// string, so each hash is self-describing and can be verified without
    /// any external configuration.
    /// Stored format: "PBKDF2$&lt;iterations&gt;$&lt;base64 salt&gt;$&lt;base64 hash&gt;"
    /// </summary>
    public static class PasswordHasher
    {
        private const int SaltSizeBytes = 16;   // 128-bit salt
        private const int HashSizeBytes = 32;   // 256-bit derived key
        private const int Iterations = 100000;

        /// <summary>Hashes a plain-text password using PBKDF2 with a freshly generated random salt.</summary>
        public static string Hash(string plainTextPassword)
        {
            byte[] salt = new byte[SaltSizeBytes];
            using (var rng = new RNGCryptoServiceProvider())
            {
                rng.GetBytes(salt);
            }

            byte[] hash;
            using (var pbkdf2 = new Rfc2898DeriveBytes(plainTextPassword, salt, Iterations))
            {
                hash = pbkdf2.GetBytes(HashSizeBytes);
            }

            return "PBKDF2$" + Iterations + "$" + Convert.ToBase64String(salt) + "$" + Convert.ToBase64String(hash);
        }

        /// <summary>Verifies a plain-text password against a previously stored PBKDF2 hash string.</summary>
        public static bool Verify(string plainTextPassword, string storedHash)
        {
            if (string.IsNullOrEmpty(storedHash)) return false;

            string[] parts = storedHash.Split('$');
            if (parts.Length != 4 || parts[0] != "PBKDF2") return false;

            int iterations;
            if (!int.TryParse(parts[1], out iterations)) return false;

            byte[] salt;
            byte[] expectedHash;
            try
            {
                salt = Convert.FromBase64String(parts[2]);
                expectedHash = Convert.FromBase64String(parts[3]);
            }
            catch (FormatException)
            {
                return false;
            }

            byte[] actualHash;
            using (var pbkdf2 = new Rfc2898DeriveBytes(plainTextPassword, salt, iterations))
            {
                actualHash = pbkdf2.GetBytes(expectedHash.Length);
            }

            return ConstantTimeEquals(actualHash, expectedHash);
        }

        /// <summary>Compares two byte arrays in constant time to avoid leaking length/content via timing.</summary>
        private static bool ConstantTimeEquals(byte[] a, byte[] b)
        {
            if (a.Length != b.Length) return false;
            int diff = 0;
            for (int i = 0; i < a.Length; i++)
            {
                diff |= a[i] ^ b[i];
            }
            return diff == 0;
        }
    }
}
