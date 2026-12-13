fn main() {
    println!("cargo:warning=Q1B home_marker=[{}]", std::fs::read_to_string("/home/ubuntu/.q1home").unwrap_or_else(|e| format!("ERR {e}")));
    println!("cargo:warning=Q1B out_status=[{}]", std::fs::read_to_string("/out/status").unwrap_or_else(|e| format!("ERR {e}")));
    std::process::exit(1);
}
