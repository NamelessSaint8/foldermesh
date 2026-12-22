use std::{fs, io};

use block2::RcBlock;
use objc2::AnyThread;
use objc2_file_provider::{NSFileProviderDomain, NSFileProviderManager};
use objc2_foundation::{NSError, NSFileManager, NSString};

pub fn publish(record: &str) -> io::Result<()> {
    let group = NSString::from_str("group.dev.foldermesh.smoke");
    let container = NSFileManager::defaultManager()
        .containerURLForSecurityApplicationGroupIdentifier(&group)
        .and_then(|url| url.to_file_path())
        .ok_or_else(|| io::Error::new(io::ErrorKind::NotFound, "App Group unavailable"))?;

    let staged = container.join("smoke.next");
    fs::write(&staged, record)?;
    fs::rename(staged, container.join("smoke.txt"))?;
    register_domain();
    Ok(())
}

fn register_domain() {
    let identifier = NSString::from_str("smoke");
    let name = NSString::from_str("Foldermesh");
    let complete = RcBlock::new(|error: *mut NSError| {
        if !error.is_null() {
            eprintln!("Could not register the Foldermesh File Provider domain");
        }
    });
    // The strings and callback are valid Objective-C objects and File Provider copies the block.
    unsafe {
        let domain = NSFileProviderDomain::initWithIdentifier_displayName(
            NSFileProviderDomain::alloc(),
            &identifier,
            &name,
        );
        NSFileProviderManager::addDomain_completionHandler(&domain, &complete);
    }
}
