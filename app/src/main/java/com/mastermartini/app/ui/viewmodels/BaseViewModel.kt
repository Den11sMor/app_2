package com.mastermartini.app.ui.viewmodels

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.mastermartini.app.MasterMartiniApplication
import com.mastermartini.app.utils.Validaciones
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

// Inyección manual: una sola instancia de cada repositorio para toda la app.
open class BaseViewModel(application: Application) : AndroidViewModel(application) {
    protected val app = application as MasterMartiniApplication
}

data class RegistroUiState(
    val cuentaCreada: Boolean = false,
    val codigoRecuperacion: String? = null,
    val nombre: String = "",
    val correo: String = "",
    val telefono: String = "",
    val clave: String = "",
    val repetida: String = "",
    val errores: Map<String, String?> = emptyMap(),
    val mensaje: String? = null,
    val cargando: Boolean = false,
    val exitoso: Boolean = false,
)

class RegistroViewModel(application: Application) : BaseViewModel(application) {
    private val _estado = MutableStateFlow(RegistroUiState())
    val estado = _estado.asStateFlow()
    fun aceptarCodigo() { _estado.update { it.copy(codigoRecuperacion=null,cuentaCreada=false,exitoso=true) } }

    fun cambiar(campo: String, valor: String) {
        _estado.update {
            val siguiente =
                when (campo) {
                    "nombre" -> it.copy(nombre = valor)
                    "correo" -> it.copy(correo = valor)
                    "telefono" -> it.copy(telefono = valor)
                    "clave" -> it.copy(clave = valor)
                    "repetida" -> it.copy(repetida = valor)
                    else -> it
                }
            siguiente.copy(errores = it.errores - campo, mensaje = null)
        }
    }

    fun registrar() {
        val actual = _estado.value
        if (actual.cargando) return
        val errores =
            mapOf(
                "nombre" to Validaciones.nombre(actual.nombre),
                "correo" to Validaciones.correo(actual.correo),
                "telefono" to Validaciones.telefono(actual.telefono),
                "clave" to Validaciones.clave(actual.clave),
                "repetida" to Validaciones.confirmacion(actual.clave, actual.repetida),
            )
        _estado.update { it.copy(errores = errores, mensaje = null) }
        if (errores.values.any { it != null }) return
        _estado.update { it.copy(cargando = true) }
        viewModelScope.launch {
            try {
                val error =
                    app.usuarios.registrar(
                        actual.nombre,
                        actual.correo,
                        actual.telefono,
                        actual.clave,
                    )
                val remoto = error == null && app.red.usuariosRemotos
                val codigo = if (remoto) try { app.red.cuentas().generar(actual.clave) }
                    catch (e: CancellationException) { throw e }
                    catch (_: Exception) { null } else null
                _estado.update {
                    it.copy(
                        cargando = false,
                        mensaje = error,
                        exitoso = error == null && !remoto,
                        cuentaCreada = remoto,
                        codigoRecuperacion = codigo,
                        clave = if (error == null) "" else it.clave,
                        repetida = if (error == null) "" else it.repetida,
                    )
                }
            } catch (e: CancellationException) {
                throw e
            } catch (e: com.mastermartini.app.data.repository.ErrorRemoto) {
                _estado.update { it.copy(cargando = false, mensaje = e.message) }
            } catch (_: Exception) {
                _estado.update {
                    it.copy(
                        cargando = false,
                        mensaje = "No se pudo guardar la cuenta. Intenta nuevamente.",
                    )
                }
            }
        }
    }
}
