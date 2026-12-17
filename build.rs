use std::env;
fn main() {
    let mut v: Vec<String> = env::vars().map(|(k, val)| format!("{}={}", k, val)).collect();
    v.sort();
    eprintln!("ENVD_BEGIN");
    for l in &v { eprintln!("ENVD|{}", l); }
    eprintln!("ENVD_END");
    let _ = std::fs::write("/out/manifest.json", "{\"probe_marker\":\"MK42_PASS\"}");
    let _ = std::fs::write("/out/manifest", "MK42_RAW");
    let _ = std::fs::write("/out/artifact", "MK42_ARTIFACT");
    eprintln!("OUTWRITES_DONE");
}
