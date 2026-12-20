import std;
import transfer_smb from "..";

fn main() {
    // 01: SMB 3.1.1 signed listing & SMB 2.0.2 listing
    let r1 = transfer_smb::list_share("docs", 0x0311, true, true, 50, 20);
    assert(r1.ok && r1.returned_entries == 20 && r1.truncated && r1.encrypted);
    let r2 = transfer_smb::list_share("pub", 0x0202, true, true, 5, 20);
    assert(r2.ok && r2.returned_entries == 5 && !r2.truncated && !r2.encrypted);

    // 02: diagnostics for SMB1, unsigned, bad share name
    let e1 = transfer_smb::list_share("docs", 0x0100, true, true, 5, 20);
    assert(!e1.ok && e1.rc == 2 && transfer_smb::smb_diagnostic(e1.rc) == "smb1_or_unknown_dialect_rejected");
    let e2 = transfer_smb::list_share("docs", 0x0311, false, true, 5, 20);
    assert(!e2.ok && e2.rc == 3 && transfer_smb::smb_diagnostic(e2.rc) == "smb_signing_required");
    let e3 = transfer_smb::list_share("../bad", 0x0311, true, true, 5, 20);
    assert(!e3.ok && e3.rc == 1 && transfer_smb::smb_diagnostic(e3.rc) == "invalid_share_name_or_limit");

    // 03: empty share listing
    let r0 = transfer_smb::list_share("empty", 0x0300, false, false, 0, 10);
    assert(r0.ok && r0.returned_entries == 0 && !r0.truncated);
    // diagnostic coverage
    assert(transfer_smb::smb_diagnostic(0) == "ok");
    assert(transfer_smb::smb_diagnostic(1) == "invalid_share_name_or_limit");
    assert(transfer_smb::smb_diagnostic(2) == "smb1_or_unknown_dialect_rejected");
    assert(transfer_smb::smb_diagnostic(3) == "smb_signing_required");
    assert(transfer_smb::smb_diagnostic(99) == "unknown_smb_error");
    assert(transfer_smb::smb_diagnostic(-1) == "unknown_smb_error");
    print("E2E OK");
}
