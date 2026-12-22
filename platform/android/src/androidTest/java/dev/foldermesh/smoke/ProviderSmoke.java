package dev.foldermesh.smoke;

import android.app.Activity;
import android.app.Instrumentation;
import android.os.Bundle;
import android.provider.DocumentsContract;

import java.io.InputStream;
import java.nio.charset.StandardCharsets;

public final class ProviderSmoke extends Instrumentation {
    @Override
    public void onCreate(Bundle arguments) {
        super.onCreate(arguments);
        start();
    }

    @Override
    public void onStart() {
        Bundle result = new Bundle();
        try {
            checkDocument();
            result.putString("stream", "Foldermesh provider smoke passed");
            finish(Activity.RESULT_OK, result);
        } catch (Exception error) {
            result.putString("stream", error.toString());
            finish(Activity.RESULT_CANCELED, result);
        }
    }

    private void checkDocument() throws Exception {
        var uri = DocumentsContract.buildDocumentUri("dev.foldermesh.smoke.documents", "smoke.txt");
        try (InputStream input = getTargetContext().getContentResolver().openInputStream(uri)) {
            String record = new String(input.readAllBytes(), StandardCharsets.UTF_8);
            if (!"Foldermesh database reopened successfully".equals(record)) {
                throw new IllegalStateException("unexpected provider data");
            }
        }
    }
}
