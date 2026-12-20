import std;
import transfer_smb from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let dialects = [0x0100, 0x0202, 0x0300, 0x0311, 0x0999];
    let totals = [0, 5, 15];
    for di in 5 {
        for ti in 3 {
            for sig in 2 {
                let r = transfer_smb::list_share("share1", dialects[di], sig == 1, true, totals[ti], 10);
                let exp = (di >= 1 && di <= 3) && sig == 1;
                let want_ret = if totals[ti] > 10 { 10 } else { totals[ti] };
                let post = if exp {
                    r.rc == 0 && r.returned_entries == want_ret && r.truncated == (totals[ti] > 10)
                } else {
                    r.rc != 0 && r.returned_entries == 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
