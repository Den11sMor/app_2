package com.mastermartini.app

import android.content.Intent
import androidx.test.core.app.ActivityScenario
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.mastermartini.app.data.local.database.AppDatabase
import kotlinx.coroutines.runBlocking
import org.junit.Assert.*
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class InicioEntregaTest {
    @Test fun conexionNuevaRenuevaLaSesionSinBorrarElUsuarioLocal() = runBlocking {
        val app = ApplicationProvider.getApplicationContext<MasterMartiniApplication>()
        app.red.guardar("http://127.0.0.1:65534/", false)
        app.usuarios.cerrarSesion()
        val correo = "sesion_${System.nanoTime()}@test.cl"
        assertNull(app.usuarios.registrar("Usuario Temporal", correo, "912345678", "Martini2026"))
        assertTrue(app.usuarios.idActual > 0)
        val entrada = Intent(app, MainActivity::class.java)
            .putExtra("conexionLocalNueva", true)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        ActivityScenario.launch<MainActivity>(entrada).use { escenario ->
            escenario.onActivity {
                assertEquals(0L, app.usuarios.idActual)
                assertTrue(app.red.usuariosRemotos)
                assertEquals("http://127.0.0.1:8080/", app.red.url)
            }
        }
        assertNotNull(AppDatabase.obtener(app).usuarioDao().buscarPorCorreo(correo))
    }
}
