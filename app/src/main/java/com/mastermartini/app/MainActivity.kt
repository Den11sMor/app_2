package com.mastermartini.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import com.mastermartini.app.ui.navigation.AppNavigation
import com.mastermartini.app.ui.theme.MasterMartiniTheme

// Punto de entrada de la aplicación
class MainActivity : ComponentActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // El boton de conectar prepara una sesion para el servidor de este PC.
        // Cerrar la sesion conserva las cuentas y favoritos guardados en Room.
        if (intent.getBooleanExtra("conexionLocalNueva", false)) {
            val app = application as MasterMartiniApplication
            app.usuarios.cerrarSesion()
            app.red.guardar("http://127.0.0.1:8080/", true)
        }

        setContent {
            MasterMartiniTheme {
                AppNavigation()
            }
        }
    }
}