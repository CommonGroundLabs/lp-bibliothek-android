package de.commongroundlabs.lpbibliothek;

import android.os.Bundle;
import androidx.activity.EdgeToEdge;
import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        registerPlugin(LocalNetPlugin.class);   // muss vor super.onCreate passieren
        super.onCreate(savedInstanceState);
        EdgeToEdge.enable(this);
    }
}
