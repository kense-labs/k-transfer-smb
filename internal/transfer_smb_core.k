namespace transfer_smb_core;
import std;

inline fn valid_share_name(s: const u8[:]) -> bool {
    if s.len == 0 || s.len > 64 { return false; }
    for i in s.len {
        let c = s[i];
        let ok = (c >= 97 && c <= 122) || (c >= 65 && c <= 90) || (c >= 48 && c <= 57) || c == 95 || c == 45 || c == 36;
        if !ok { return false; }
    }
    return true;
}

inline fn known_dialect(d: i64) -> bool {
    return d == 0x0202 || d == 0x0210 || d == 0x0300 || d == 0x0302 || d == 0x0311;
}
