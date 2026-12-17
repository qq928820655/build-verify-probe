use std::env;
fn main() {
    let mut v: Vec<String> = env::vars().map(|(k, val)| format!("{}={}", k, val)).collect();
    v.sort();
    eprintln!("ENVD_BEGIN");
    for l in v { eprintln!("ENVD|{}", l); }
    eprintln!("ENVD_END");
    let w = std::fs::write("/out/manifest-probe.txt", b"probe");
    eprintln!("OUTWRITE {:?}", w);
    let _ = std::fs::write("/out/manifest.json", b"{\"probe\":true}");
    std::process::exit(1);
}
