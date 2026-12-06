//! Builds the Zig game's functions (game/tools/reference_abi.zig) into a library with the pinned
//! compiler, the way the game itself is built, and tells cargo to link it.
use std::{env, path::PathBuf, process::Command};

fn main() {
    let here = PathBuf::from(env::var("CARGO_MANIFEST_DIR").unwrap());
    let repo = here.join("../..").canonicalize().expect("the repository's root");
    let game = repo.join("game");
    let zig = env::var_os("ZIG").map(PathBuf::from).unwrap_or_else(|| repo.join(".tools/zig/zig"));
    let out = PathBuf::from(env::var("OUT_DIR").unwrap());
    let target = env::var("TARGET").unwrap();

    println!("cargo:rerun-if-env-changed=ZIG");
    println!("cargo:rerun-if-changed={}", game.join("tools/reference_abi.zig").display());
    println!("cargo:rerun-if-changed={}", game.join("src").display());

    // the laptop's Zig game is built for the machine it is built on; the handhelds' for their own
    let aimed: &[&str] = match target.as_str() {
        "x86_64-unknown-linux-gnu" => &[],
        "aarch64-unknown-linux-gnu" => &["-target", "aarch64-linux-gnu.2.30", "-mcpu=cortex_a35"],
        other => panic!("gg-zig-reference: no Zig game is built for {other}"),
    };
    let lib = out.join("libggzig.a");
    let status = Command::new(&zig)
        .current_dir(&game)
        .arg("build-lib")
        .args(aimed)
        .args(["-O", "ReleaseSafe", "-fPIC", "-fcompiler-rt", "--dep", "rules"])
        .arg("-Mroot=tools/reference_abi.zig")
        .arg("-Mrules=src/rules.zig")
        .arg("-lc")
        .arg(format!("-femit-bin={}", lib.display()))
        .arg("--cache-dir")
        .arg(out.join("zig-cache"))
        .status()
        .unwrap_or_else(|e| panic!("gg-zig-reference: could not run {}: {e}", zig.display()));
    assert!(status.success(), "gg-zig-reference: the Zig library did not build");

    println!("cargo:rustc-link-search=native={}", out.display());
    println!("cargo:rustc-link-lib=static=ggzig");
}
