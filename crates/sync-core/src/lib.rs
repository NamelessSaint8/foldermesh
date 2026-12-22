//! Shared types for the Foldermesh engine.

pub const SMOKE_RECORD: &str = "Foldermesh database reopened successfully";

pub fn verify_smoke_record(actual: &str) -> std::io::Result<()> {
    if actual != SMOKE_RECORD {
        return Err(std::io::Error::new(
            std::io::ErrorKind::InvalidData,
            "unexpected database smoke record",
        ));
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn verifies_the_exact_record() {
        assert!(verify_smoke_record(SMOKE_RECORD).is_ok());
        assert_eq!(
            verify_smoke_record("").unwrap_err().kind(),
            std::io::ErrorKind::InvalidData
        );
    }
}
