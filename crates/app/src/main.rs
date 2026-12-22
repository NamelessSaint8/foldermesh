use std::path::PathBuf;

fn main() -> foldermesh_app::AppResult<()> {
    let mut arguments = std::env::args_os().skip(1);
    if arguments.next().as_deref() == Some(std::ffi::OsStr::new("--smoke")) {
        let directory = arguments
            .next()
            .ok_or("usage: foldermesh --smoke DATA_DIR")?;
        println!("{}", foldermesh_app::smoke(&PathBuf::from(directory))?);
        return Ok(());
    }

    foldermesh_app::run(&data_dir()?)
}

fn data_dir() -> foldermesh_app::AppResult<PathBuf> {
    if let Some(directory) = std::env::var_os("FOLDERMESH_DATA_DIR") {
        return Ok(PathBuf::from(directory));
    }
    #[cfg(target_os = "windows")]
    let directory = std::env::var_os("LOCALAPPDATA").map(PathBuf::from);
    #[cfg(any(target_os = "macos", target_os = "ios"))]
    let directory = std::env::var_os("HOME")
        .map(PathBuf::from)
        .map(|home| home.join("Library/Application Support"));
    #[cfg(not(any(target_os = "windows", target_os = "macos", target_os = "ios")))]
    let directory = std::env::var_os("XDG_DATA_HOME")
        .map(PathBuf::from)
        .or_else(|| std::env::var_os("HOME").map(|home| PathBuf::from(home).join(".local/share")));

    Ok(directory
        .ok_or("could not find the app data directory")?
        .join("Foldermesh"))
}
