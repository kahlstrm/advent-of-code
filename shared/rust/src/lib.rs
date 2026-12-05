use std::{
    env, fs,
    path::{Path, PathBuf},
    process,
};

pub mod matrixwalkerer;

fn resolve_input_path(bin_name: &str, args: &[String]) -> Result<PathBuf, String> {
    let default_path = Path::new("src/inputs").join(bin_name);
    match args {
        [] => Ok(default_path),
        [flag] if flag == "--example" => Ok(Path::new("src/inputs").join(format!("{bin_name}.example"))),
        [path] if !path.starts_with('-') => Ok(PathBuf::from(path)),
        _ => Err(format!("Usage: {bin_name} [--example | INPUT_PATH]")),
    }
}

fn current_input_path() -> PathBuf {
    let bin_name = env::current_exe()
        .ok()
        .and_then(|p| p.file_stem().map(|s| s.to_string_lossy().into_owned()))
        .unwrap_or_else(|| {
            eprintln!("Could not determine binary name");
            process::exit(1);
        });
    let args: Vec<String> = env::args().skip(1).collect();
    resolve_input_path(&bin_name, &args).unwrap_or_else(|msg| {
        eprintln!("{msg}");
        process::exit(1);
    })
}

pub fn read_input() -> String {
    let path = current_input_path();
    fs::read_to_string(&path).unwrap_or_else(|err| {
        eprintln!("Could not read puzzle input {}: {err}", path.display());
        process::exit(1);
    })
}

pub fn read_input_bytes() -> Vec<u8> {
    let path = current_input_path();
    fs::read(&path).unwrap_or_else(|err| {
        eprintln!("Could not read puzzle input {}: {err}", path.display());
        process::exit(1);
    })
}

pub fn count_digits(num: usize) -> u32 {
    num.ilog10() + 1
}
pub fn split_number(num: usize) -> (usize, usize) {
    let digits = count_digits(num);
    assert!(digits % 2 == 0);
    let mul = 10_usize.pow(digits / 2);
    let upper = num / 10_usize.pow(digits / 2);
    let lower = num % (upper * mul);
    (upper, lower)
}
#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn resolve_input_path_defaults_and_overrides() {
        assert_eq!(
            resolve_input_path("day04", &[]).unwrap(),
            PathBuf::from("src/inputs/day04")
        );
        assert_eq!(
            resolve_input_path("day04", &["--example".into()]).unwrap(),
            PathBuf::from("src/inputs/day04.example")
        );
        assert_eq!(
            resolve_input_path("day04", &["custom.txt".into()]).unwrap(),
            PathBuf::from("custom.txt")
        );
        assert!(resolve_input_path("day04", &["--unknown".into()]).is_err());
    }

    #[test]
    fn count_digits_works() {
        for num in 1..10000 {
            assert_eq!(count_digits(num), num.to_string().len() as u32);
        }
    }
    #[test]
    fn split_number_works() {
        let stone = 1234;
        assert_eq!(split_number(stone), (12, 34))
    }
}
