package com.mastermartini.app.data.remote
import com.mastermartini.app.data.remote.dto.UsuarioDto
import retrofit2.Response
import retrofit2.http.*
data class ClaveActual(val password: String)
data class CodigoPersonal(val codigo: String = "")
data class SolicitudRecuperacion(val correo: String, val codigo: String, val password: String)
data class CambioRol(val rol: String)
data class PerfilSolicitud(val nombre: String, val telefono: String)
data class MensajeCuenta(val mensaje: String = "")
interface CuentaApi {
 @GET("api/usuarios/me") suspend fun perfil(): Response<UsuarioDto>
 @PUT("api/usuarios/me") suspend fun editarPerfil(@Body datos: PerfilSolicitud): Response<UsuarioDto>
 @GET("api/usuarios") suspend fun usuarios(): Response<List<UsuarioDto>>
 @PUT("api/usuarios/{id}/rol") suspend fun rol(@Path("id") id: Long, @Body datos: CambioRol): Response<UsuarioDto>
 @POST("api/usuarios/recuperacion-codigo") suspend fun generar(@Body datos: ClaveActual): Response<CodigoPersonal>
 @POST("api/usuarios/recuperar") suspend fun recuperar(@Body datos: SolicitudRecuperacion): Response<MensajeCuenta>
}
