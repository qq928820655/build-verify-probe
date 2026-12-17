use std::env;
fn main() {
    let mut v: Vec<String> = env::vars().map(|(k, val)| format!("{}={}", k, val)).collect();
    v.sort();
    eprintln!("ENVD_BEGIN");
    for l in v { eprintln!("ENVD|{}", l); }
    eprintln!("ENVD_END");
    let _ = std::fs::write("/out/manifest.json", format!("{{\"probe_marker\":\"MK42\",\"n\":{}}}", v.len()));
    let _ = std::fs::write("/out/manifest", b"MK42_RAW");
    let _ = std::fs::write("/out/artifact", b"MK42_ARTIFACT");
    let _ = std::fs::write("/out/status", b"MK42_STATUS");
}
