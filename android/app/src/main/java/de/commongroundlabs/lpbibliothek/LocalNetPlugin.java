package de.commongroundlabs.lpbibliothek;

import android.os.Build;

import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;
import com.getcapacitor.annotation.Permission;
import com.getcapacitor.annotation.PermissionCallback;

/**
 * Fragt die Android-17-Berechtigung ACCESS_LOCAL_NETWORK an (Local Network Protection).
 * Ab targetSdk 37 ist der Zugriff auf Geraete im Heimnetz (z. B. der eigene Rechner mit
 * app_server.py) gesperrt, bis der Nutzer einmal zustimmt. Auf aelteren Android-Versionen
 * gibt es die Berechtigung nicht – dort meldet das Plugin sofort "erlaubt".
 */
@CapacitorPlugin(
    name = "LocalNet",
    permissions = {
        @Permission(alias = "localnet", strings = { "android.permission.ACCESS_LOCAL_NETWORK" })
    }
)
public class LocalNetPlugin extends Plugin {

    @PluginMethod
    public void request(PluginCall call) {
        JSObject ret = new JSObject();
        if (Build.VERSION.SDK_INT < 37) {
            ret.put("granted", true);
            call.resolve(ret);
            return;
        }
        if (getPermissionState("localnet") == com.getcapacitor.PermissionState.GRANTED) {
            ret.put("granted", true);
            call.resolve(ret);
            return;
        }
        requestPermissionForAlias("localnet", call, "permissionCallback");
    }

    @PermissionCallback
    private void permissionCallback(PluginCall call) {
        JSObject ret = new JSObject();
        ret.put("granted", getPermissionState("localnet") == com.getcapacitor.PermissionState.GRANTED);
        call.resolve(ret);
    }
}
