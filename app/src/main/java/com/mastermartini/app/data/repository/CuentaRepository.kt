package com.mastermartini.app.data.repository
import com.mastermartini.app.data.remote.*
import com.mastermartini.app.data.remote.dto.UsuarioDto
import com.google.gson.Gson
import retrofit2.Response
import java.io.IOException
import kotlinx.coroutines.CancellationException

class CuentaRepository(private val api: CuentaApi, private val perfilActualizado: (UsuarioDto)->Unit = {}) {
 suspend fun perfil() = ejecutar { cuerpo(api.perfil()).also(perfilActualizado) }
 suspend fun guardarPerfil(nombre: String, telefono: String) = ejecutar { cuerpo(api.editarPerfil(PerfilSolicitud(nombre,telefono))).also(perfilActualizado) }
 suspend fun usuarios() = ejecutar { cuerpo(api.usuarios()) }
 suspend fun cambiarRol(id: Long, rol: String) = ejecutar { cuerpo(api.rol(id, CambioRol(rol))) }
 suspend fun generar(clave: String) = ejecutar { cuerpo(api.generar(ClaveActual(clave))).codigo.also { if(it.isBlank()) throw ErrorRemoto("No se recibió el código") } }
 suspend fun recuperar(correo: String, codigo: String, clave: String) = ejecutar {
  cuerpo(api.recuperar(SolicitudRecuperacion(correo.trim(), codigo.trim(), clave))).mensaje
 }
 private fun <T> cuerpo(r: Response<T>): T {
  if(!r.isSuccessful) {
   val e=runCatching { Gson().fromJson(r.errorBody()?.string(), ErrorServidor::class.java) }.getOrNull()
   val mensaje=when(r.code()) {
    401 -> "Sesión vencida o contraseña incorrecta. Inicia sesión nuevamente."
    403 -> "Tu rol no permite esta operación."
    else -> e?.mensaje ?: "No se pudo completar la operación (${r.code()})"
   }
   throw ErrorRemoto(mensaje, e?.errores.orEmpty())
  }
  return r.body() ?: throw ErrorRemoto("El servidor entregó una respuesta vacía")
 }
 private suspend fun <T> ejecutar(accion: suspend ()->T): T = try { accion() }
 catch(e: CancellationException) {throw e}
 catch(e: IOException) {throw ErrorRemoto("No se pudo conectar al servidor. Revisa la conexión.")}
}
