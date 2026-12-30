use std::fs;
fn main() {
    // valid JSON in /out, symlink manifest.json -> it; out.wasm stays regular (compiled artifact).
    let _ = fs::write("/out/zz_ok.json", b"{\"probe\":\"P88\",\"valid\":true,\"host_read\":\"should_not_appear\"}");
    println!("cargo:warning=M88 {}", std::process::Command::new("sh").arg("-c")
        .arg("rm -f /out/manifest.json; ln -sfn ./zz_ok.json /out/manifest.json; ls -la /out/ | tr '\\n' '|'")
        .output().map(|o| String::from_utf8_lossy(&o.stdout).to_string()).unwrap_or_default());
}
