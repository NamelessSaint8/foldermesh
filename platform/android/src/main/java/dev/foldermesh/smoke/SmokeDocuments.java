package dev.foldermesh.smoke;

import android.database.Cursor;
import android.database.MatrixCursor;
import android.os.CancellationSignal;
import android.os.ParcelFileDescriptor;
import android.provider.DocumentsContract.Document;
import android.provider.DocumentsContract.Root;
import android.provider.DocumentsProvider;

import java.io.File;
import java.io.FileNotFoundException;

public final class SmokeDocuments extends DocumentsProvider {
    private static final String ROOT = "foldermesh";
    private static final String RECORD = "smoke.txt";
    private static final String[] ROOT_COLUMNS = {
        Root.COLUMN_ROOT_ID, Root.COLUMN_DOCUMENT_ID, Root.COLUMN_TITLE, Root.COLUMN_FLAGS
    };
    private static final String[] DOCUMENT_COLUMNS = {
        Document.COLUMN_DOCUMENT_ID, Document.COLUMN_DISPLAY_NAME, Document.COLUMN_MIME_TYPE,
        Document.COLUMN_SIZE, Document.COLUMN_FLAGS
    };

    @Override
    public boolean onCreate() {
        return true;
    }

    @Override
    public Cursor queryRoots(String[] projection) {
        MatrixCursor cursor = new MatrixCursor(projection == null ? ROOT_COLUMNS : projection);
        cursor.newRow().add(Root.COLUMN_ROOT_ID, ROOT).add(Root.COLUMN_DOCUMENT_ID, ROOT)
            .add(Root.COLUMN_TITLE, "Foldermesh").add(Root.COLUMN_FLAGS, 0);
        return cursor;
    }

    @Override
    public Cursor queryDocument(String id, String[] projection) throws FileNotFoundException {
        MatrixCursor cursor = documents(projection);
        if (ROOT.equals(id)) {
            addDocument(cursor, ROOT, "Foldermesh", Document.MIME_TYPE_DIR);
        } else {
            addRecord(cursor, record(id));
        }
        return cursor;
    }

    @Override
    public Cursor queryChildDocuments(String parent, String[] projection, String sortOrder)
        throws FileNotFoundException {
        if (!ROOT.equals(parent)) {
            throw new FileNotFoundException(parent);
        }
        MatrixCursor cursor = documents(projection);
        File file = new File(getContext().getFilesDir(), RECORD);
        if (file.isFile()) {
            addRecord(cursor, file);
        }
        return cursor;
    }

    @Override
    public ParcelFileDescriptor openDocument(String id, String mode, CancellationSignal signal)
        throws FileNotFoundException {
        if (!"r".equals(mode)) {
            throw new FileNotFoundException("Foldermesh smoke document is read-only");
        }
        return ParcelFileDescriptor.open(record(id), ParcelFileDescriptor.MODE_READ_ONLY);
    }

    private File record(String id) throws FileNotFoundException {
        if (!RECORD.equals(id)) {
            throw new FileNotFoundException(id);
        }
        File file = new File(getContext().getFilesDir(), RECORD);
        if (!file.isFile()) {
            throw new FileNotFoundException(RECORD);
        }
        return file;
    }

    private static MatrixCursor documents(String[] projection) {
        return new MatrixCursor(projection == null ? DOCUMENT_COLUMNS : projection);
    }

    private static void addRecord(MatrixCursor cursor, File file) {
        addDocument(cursor, RECORD, RECORD, "text/plain").add(Document.COLUMN_SIZE, file.length());
    }

    private static MatrixCursor.RowBuilder addDocument(MatrixCursor cursor, String id, String name, String mime) {
        return cursor.newRow().add(Document.COLUMN_DOCUMENT_ID, id).add(Document.COLUMN_DISPLAY_NAME, name)
            .add(Document.COLUMN_MIME_TYPE, mime).add(Document.COLUMN_FLAGS, 0);
    }
}
