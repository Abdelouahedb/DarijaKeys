fn main(){println!("cargo:rustc-cdylib-link-arg={}/icons.o",env!("CARGO_MANIFEST_DIR"));}
