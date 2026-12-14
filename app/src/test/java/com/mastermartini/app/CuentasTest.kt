package com.mastermartini.app

import com.mastermartini.app.data.remote.*
import com.mastermartini.app.data.remote.dto.UsuarioDto
import com.mastermartini.app.data.repository.*
import com.mastermartini.app.domain.model.RolUsuario
import com.mastermartini.app.ui.viewmodels.*
import com.mastermartini.app.utils.ValidacionesRecuperacion
import io.mockk.*
import kotlinx.coroutines.*
import kotlinx.coroutines.test.*
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.ResponseBody.Companion.toResponseBody
import org.junit.Assert.*
import org.junit.Rule
import org.junit.Test
import retrofit2.Response

class CuentasTest {
 @get:Rule val main=MainDispatcherRule()
 private val codigo="ab".repeat(24)
 private val alumno=UsuarioDto(1,"Alumno Prueba","alumno@test.cl",rol="ESTUDIANTE")
 private fun llenar(vm:RecuperacionViewModel) {
  vm.cambiar("correo","alumno@test.cl");vm.cambiar("codigo",codigo)
  vm.cambiar("clave","NuevaMartini2026");vm.cambiar("repetida","NuevaMartini2026")
 }
 @Test fun matrizDePermisosCoincideConLosCuatroRoles() {
  assertEquals(4,RolUsuario.entries.size)
  for(rol in RolUsuario.entries)for(tipo in listOf("Curso","Receta","Video")) {
   val esperado=rol==RolUsuario.ADMINISTRADOR || rol==RolUsuario.INSTRUCTOR&&tipo!="Receta" || rol==RolUsuario.EDITOR&&tipo=="Receta"
   assertEquals(esperado,rol.puedeEditar(tipo));assertTrue(rol.etiqueta.isNotBlank())
  }
  assertEquals(RolUsuario.ESTUDIANTE,RolUsuario.desde("INVENTADO"));assertEquals(RolUsuario.ESTUDIANTE,RolUsuario.desde(null))
 }
 @Test fun validaDatosAntesDeEnviarYAdmiteCodigoAgrupado() {
  assertEquals(setOf("correo","codigo","clave","repetida"),ValidacionesRecuperacion.validar("","","","distinta").keys)
  assertTrue(ValidacionesRecuperacion.validar("a@test.cl",codigo.chunked(8).joinToString("-"),"Nueva2026","Nueva2026").isEmpty())
  assertTrue(ValidacionesRecuperacion.validar("a@test.cl","z".repeat(48),"Nueva2026","Nueva2026").containsKey("codigo"))
 }
 @Test fun recuperacionValidaYBorraSecretosAlTerminar()=runTest {
  val repo=mockk<CuentaRepository>();coEvery{repo.recuperar(any(),any(),any())} returns "Contraseña actualizada"
  val vm=RecuperacionViewModel(repo);vm.recuperar();assertEquals(3,vm.estado.value.errores.size)
  llenar(vm);vm.cambiar("desconocido","");vm.recuperar();advanceUntilIdle()
  assertTrue(vm.estado.value.listo);assertFalse(vm.estado.value.ocupado);assertEquals("",vm.estado.value.codigo);assertEquals("",vm.estado.value.clave);assertEquals("",vm.estado.value.repetida)
  vm.recuperar();coVerify(exactly=1){repo.recuperar("alumno@test.cl",codigo,"NuevaMartini2026")}
 }
 @Test fun muestraErroresDeServidorPorCampoYPermiteCorregir()=runTest {
  val repo=mockk<CuentaRepository>();coEvery{repo.recuperar(any(),any(),any())} throws ErrorRemoto("Revisa datos",mapOf("password" to "Clave inválida"))
  val vm=RecuperacionViewModel(repo);llenar(vm);vm.recuperar();advanceUntilIdle()
  assertFalse(vm.estado.value.listo);assertEquals("Clave inválida",vm.estado.value.errores["clave"]);assertEquals("Revisa datos",vm.estado.value.mensaje)
  vm.cambiar("clave","Otra2026");assertFalse(vm.estado.value.errores.containsKey("clave"));assertNull(vm.estado.value.mensaje)
 }
 @Test fun recuperacionNoQuedaBloqueadaNiRepiteSolicitudes()=runTest {
  val repo=mockk<CuentaRepository>();val pendiente=CompletableDeferred<String>()
  coEvery{repo.recuperar(any(),any(),any())} coAnswers {pendiente.await()}
  val vm=RecuperacionViewModel(repo);llenar(vm);vm.recuperar();vm.recuperar();assertTrue(vm.estado.value.ocupado)
  pendiente.completeExceptionally(IllegalStateException());advanceUntilIdle();assertFalse(vm.estado.value.ocupado);assertNotNull(vm.estado.value.mensaje)
  coVerify(exactly=1){repo.recuperar(any(),any(),any())}
 }
 @Test fun cuentaCargaSoloUsuariosParaAdministradorYCambiaRoles()=runTest {
  val repo=mockk<CuentaRepository>();coEvery{repo.perfil()} returns alumno.copy(rol="ADMINISTRADOR")
  coEvery{repo.usuarios()} returns listOf(alumno);coEvery{repo.cambiarRol(1,"EDITOR")} returns alumno.copy(rol="EDITOR")
  val vm=CuentaViewModel(repo);advanceUntilIdle();assertEquals(RolUsuario.ADMINISTRADOR,vm.estado.value.rol);assertEquals(1,vm.estado.value.usuarios.size)
  vm.cambiarRol(1,RolUsuario.EDITOR);advanceUntilIdle();assertTrue(vm.estado.value.mensaje!!.contains("iniciar sesión"));assertFalse(vm.estado.value.ocupado)
 }
 @Test fun cuentaNoAdminNoPideListadoYGeneraCodigoProtegido()=runTest {
  val repo=mockk<CuentaRepository>();coEvery{repo.perfil()} returns alumno;coEvery{repo.generar("Martini2026")} returns codigo
  val vm=CuentaViewModel(repo);advanceUntilIdle();coVerify(exactly=0){repo.usuarios()}
  vm.generar();assertNotNull(vm.estado.value.errorClave);vm.clave("Martini2026");assertNull(vm.estado.value.errorClave)
  vm.generar();advanceUntilIdle();assertEquals(codigo,vm.estado.value.codigo);assertEquals("",vm.estado.value.clave)
  vm.ocultarCodigo();assertNull(vm.estado.value.codigo)
 }
 @Test fun cuentaManejaErroresYEvitaOperacionesDuplicadas()=runTest {
  val repo=mockk<CuentaRepository>();coEvery{repo.perfil()} throws ErrorRemoto("Sesión vencida")
  val vm=CuentaViewModel(repo);advanceUntilIdle();assertEquals("Sesión vencida",vm.estado.value.mensaje)
  coEvery{repo.perfil()} throws IllegalStateException();vm.actualizar();advanceUntilIdle();assertFalse(vm.estado.value.ocupado)
  coEvery{repo.perfil()} returns alumno;vm.actualizar();advanceUntilIdle()
  val p=CompletableDeferred<String>();coEvery{repo.generar(any())} coAnswers{p.await()}
  vm.clave("Martini2026");vm.generar();vm.generar();assertTrue(vm.estado.value.ocupado)
  p.complete(codigo);advanceUntilIdle();coVerify(exactly=1){repo.generar(any())}
 }
 @Test fun repositoryConsumeLosEndpointsYActualizaElPerfil()=runTest {
  val api=mockk<CuentaApi>();var recibido:UsuarioDto?=null
  coEvery{api.perfil()} returns Response.success(alumno);coEvery{api.usuarios()} returns Response.success(listOf(alumno))
  coEvery{api.editarPerfil(PerfilSolicitud("Alumno Nuevo","912345678"))} returns Response.success(alumno.copy(nombre="Alumno Nuevo"))
  coEvery{api.rol(1,CambioRol("EDITOR"))} returns Response.success(alumno.copy(rol="EDITOR"))
  coEvery{api.generar(ClaveActual("Martini2026"))} returns Response.success(CodigoPersonal(codigo))
  coEvery{api.recuperar(SolicitudRecuperacion("alumno@test.cl",codigo,"Nueva2026"))} returns Response.success(MensajeCuenta("Actualizada"))
  val repo=CuentaRepository(api){recibido=it};assertEquals(alumno,repo.perfil());assertEquals(alumno,recibido)
  assertEquals(1,repo.usuarios().size);assertEquals("EDITOR",repo.cambiarRol(1,"EDITOR").rol);assertEquals(codigo,repo.generar("Martini2026"))
  assertEquals("Alumno Nuevo",repo.guardarPerfil("Alumno Nuevo","912345678").nombre)
  assertEquals("Actualizada",repo.recuperar(" alumno@test.cl "," $codigo ","Nueva2026"))
 }
 @Test fun repositoryRechazaRespuestasVaciasYErroresHttp()=runTest {
  val api=mockk<CuentaApi>();val repo=CuentaRepository(api)
  for(status in listOf(400,401,403,404,500)) {
   coEvery{api.perfil()} returns Response.error(status,"{\"mensaje\":\"Error controlado\",\"errores\":{\"correo\":\"Inválido\"}}".toResponseBody("application/json".toMediaType()))
   try {repo.perfil();fail()}catch(e:ErrorRemoto){assertNotNull(e.message);assertEquals("Inválido",e.campos["correo"])}
  }
  coEvery{api.perfil()} returns Response.success(null);try{repo.perfil();fail()}catch(e:ErrorRemoto){assertTrue(e.message!!.contains("vacía"))}
  coEvery{api.generar(any())} returns Response.success(CodigoPersonal(""));try{repo.generar("x");fail()}catch(e:ErrorRemoto){assertTrue(e.message!!.contains("código"))}
  coEvery{api.perfil()} throws java.io.IOException();try{repo.perfil();fail()}catch(e:ErrorRemoto){assertTrue(e.message!!.contains("conectar"))}
  coEvery{api.perfil()} throws CancellationException();try{repo.perfil();fail()}catch(_:CancellationException){}
 }
}
