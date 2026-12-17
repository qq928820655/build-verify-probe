use std::env;
fn main() {
    let fm = env::var("FREE_MINT_BUILD_IN_PROGRESS").unwrap_or_else(|_| "ABSENT".into());
    let my = env::var("MY_PROBE_ENV").unwrap_or_else(|_| "ABSENT".into());
    let cs = env::var("CLANG_SOURCE").unwrap_or_else(|_| "ABSENT".into());
    let rp = env::var("REMAP_PREFIX").unwrap_or_else(|_| "ABSENT".into());
    let cc = env::var("CC_wasm32_unknown_unknown").unwrap_or_else(|_| "ABSENT".into());
    eprintln!("PROBE_ENV fm=[{}] my=[{}] cs=[{}] rp=[{}] cc=[{}]", fm, my, cs, rp, cc);
    panic!("PROBE_END");
}
