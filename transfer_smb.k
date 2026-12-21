namespace transfer_smb;
import std;
import .internal.transfer_smb_core;

struct ShareListResult {
    ok:               bool = false,
    rc:               i64  = 0,
    returned_entries: i64  = 0,
    truncated:        bool = false,
    encrypted:        bool = false,
}

inline fn smb_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_share_name_or_limit"; }
    if rc == 2 { return "smb1_or_unknown_dialect_rejected"; }
    if rc == 3 { return "smb_signing_required"; }
    return "unknown_smb_error";
}

inline fn list_share(
    share:           const u8[:],
    dialect:         i64,
    signed:          bool,
    require_signing: bool,
    total_entries:   i64,
    max_entries:     i64,
) -> ShareListResult {
    if !transfer_smb_core::valid_share_name(share) || total_entries < 0 || max_entries < 1 {
        return ShareListResult { ok: false, rc: 1, .. };
    }
    if dialect < 0x0202 || !transfer_smb_core::known_dialect(dialect) {
        return ShareListResult { ok: false, rc: 2, .. };
    }
    if require_signing && !signed {
        return ShareListResult { ok: false, rc: 3, .. };
    }
    let ret = if total_entries > max_entries { max_entries } else { total_entries };
    return ShareListResult {
        ok:               true,
        rc:               0,
        returned_entries: ret,
        truncated:        total_entries > max_entries,
        encrypted:        dialect >= 0x0300,
    };
}
