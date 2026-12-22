use foldermesh_sync_core::{SMOKE_RECORD, verify_smoke_record};
use turso::{Builder, Connection};

const MIGRATION: &str = include_str!("../sql/001-smoke.sql");

pub async fn reopen_smoke(path: &str) -> Result<String, turso::Error> {
    {
        let database = Builder::new_local(path).build().await?;
        let mut connection = database.connect()?;
        connection.execute(MIGRATION, ()).await?;
        let transaction = connection.transaction().await?;
        transaction
            .execute(
                "INSERT INTO smoke_record VALUES (1, ?1) ON CONFLICT (id) DO NOTHING",
                [SMOKE_RECORD],
            )
            .await?;
        transaction.commit().await?;
    }

    let database = Builder::new_local(path).build().await?;
    read_smoke_record(&database.connect()?).await
}

async fn read_smoke_record(connection: &Connection) -> Result<String, turso::Error> {
    let mut rows = connection
        .query("SELECT value FROM smoke_record WHERE id = 1", ())
        .await?;
    let row = rows
        .next()
        .await?
        .ok_or(turso::Error::QueryReturnedNoRows)?;
    let value: String = row.get(0)?;
    verify_smoke_record(&value).map_err(|error| turso::Error::Error(error.to_string()))?;
    Ok(value)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn migrates_and_reopens_a_disk_database_repeatedly() {
        let dir = tempfile::tempdir().unwrap();
        let path = dir.path().join("index.db");
        let path = path.to_str().unwrap();
        for _ in 0..2 {
            assert_eq!(
                pollster::block_on(reopen_smoke(path)).unwrap(),
                SMOKE_RECORD
            );
        }
    }

    #[test]
    fn detects_bad_existing_data_without_replacing_it() {
        let dir = tempfile::tempdir().unwrap();
        let path = dir.path().join("index.db");
        let path = path.to_str().unwrap();
        pollster::block_on(async {
            {
                let database = Builder::new_local(path).build().await.unwrap();
                let connection = database.connect().unwrap();
                connection.execute(MIGRATION, ()).await.unwrap();
                connection
                    .execute("INSERT INTO smoke_record VALUES (1, 'wrong')", ())
                    .await
                    .unwrap();
            }
            assert!(reopen_smoke(path).await.is_err());
            assert!(reopen_smoke(path).await.is_err());
        });
    }
}
