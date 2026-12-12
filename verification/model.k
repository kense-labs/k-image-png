import std;
import image_png from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    let kinds = [0, 2, 4, 6, 3, 7]; let widths = [1, 3, 2, 4, 0, 0];
    for w in 5 { for h in 5 { for color in 6 { for delta in 3 {
        var bytes: u8[13] = [0; 13]; bytes[3] = w as u8; bytes[7] = h as u8; bytes[8] = 8; bytes[9] = kinds[color] as u8;
        var info = image_png::Info { width: 77, height: 88, .. };
        let rc = image_png::header(bytes[..], w * h * widths[color] + delta - 1, info);
        let want = w != 0 && h != 0 && color < 4 && delta > 0;
        law(k, want, rc == 0, if want { info.width == w && info.height == h && info.channels == widths[color] } else { info.width == 77 && info.height == 88 }); k += 1;
    } } } }
}
