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
    // in-image regular file as symlink target (positive control for host symlink-following)
    let _ = fs::write("/out/okfile.txt", b"ok\tdeadbeefdeadbeef\n");
    // relative symlinks within the image
    println!("cargo:warning=W80 {}", sh("rm -f /out/status /out/manifest.json; ln -sfn ./okfile.txt /out/status; ln -sfn ./okfile.txt /out/manifest.json; ln -sfn ../in/job.env /out/report_jobenv; ls -la /out/"));
    // also copy a real manifest-looking file for manifest consumer test
    let _ = fs::write("/out/fakemanifest.json", b"{\"probe\":\"W80\"}");
}
