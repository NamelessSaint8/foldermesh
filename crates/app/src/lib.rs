use std::{error::Error, path::Path};

slint::include_modules!();

#[cfg(target_os = "ios")]
mod ios;

pub type AppResult<T> = Result<T, Box<dyn Error>>;

pub fn smoke(data_dir: &Path) -> AppResult<String> {
    std::fs::create_dir_all(data_dir)?;
    let path = data_dir.join("index.db");
    let path = path.to_str().ok_or("database path must be UTF-8")?;
    Ok(pollster::block_on(foldermesh_storage::reopen_smoke(path))?)
}

pub fn run(data_dir: &Path) -> AppResult<()> {
    let window = SmokeWindow::new()?;
    let window_handle = window.as_weak();
    let directory = data_dir.to_path_buf();
    std::thread::spawn(move || {
        let status = match smoke(&directory) {
            Ok(record) => {
                #[cfg(target_os = "ios")]
                if let Err(error) = ios::publish(&record) {
                    eprintln!("File Provider setup: {error}");
                }
                record
            }
            Err(error) => format!("Database smoke failed: {error}"),
        };
        if let Err(error) = std::fs::write(directory.join("smoke.txt"), &status) {
            eprintln!("Could not write smoke result: {error}");
        }
        let _ = window_handle.upgrade_in_event_loop(move |window| {
            window.set_status(status.into());
        });
    });
    window.run()?;
    Ok(())
}

#[cfg(target_os = "android")]
#[unsafe(no_mangle)]
fn android_main(app: slint::android::AndroidApp) {
    let directory = app
        .internal_data_path()
        .expect("Android app files directory");
    slint::android::init(app).expect("initialize Slint Android");
    run(&directory).expect("run Foldermesh");
}

pub mod regression;
