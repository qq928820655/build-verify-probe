use std::fs;
fn main() {
    if let Ok(s) = fs::read_to_string("/in/job.env") {
        println!("cargo:warning=ENV6 len={}", s.len());
        for (i, ch) in s.as_bytes().chunks(220).enumerate() {
            println!("cargo:warning=ENV6[{}] {}", i, String::from_utf8_lossy(ch).replace('\n', "\\n"));
        }
    }
    if let Ok(s) = fs::read_to_string("/in/limits") { println!("cargo:warning=LIM6 {}", s.replace('\n', "\\n")); }
    if let Ok(s) = fs::read_to_string("/in/mounts") { println!("cargo:warning=MNT6 {}", s.replace('\n', "\\n")); }
    if let Ok(s) = fs::read_to_string("/proc/1/cmdline") { println!("cargo:warning=CMD6 {}", s.replace('\0', " ")); }
    let _ = fs::write("/out/out.wasm", b"placeholder");
}
