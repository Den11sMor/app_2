package com.mastermartini.app
import com.mastermartini.app.data.remote.NetworkModule
import com.mastermartini.app.data.repository.*
import com.mastermartini.app.ui.viewmodels.RegistroViewModel
import io.mockk.*
import kotlinx.coroutines.test.*
import org.junit.*
import org.junit.Assert.*
class RegistroRecuperacionTest {
 @get:Rule val main=MainDispatcherRule()
 private fun preparar(cuentas:CuentaRepository):RegistroViewModel {
  val app=mockk<MasterMartiniApplication>();val usuarios=mockk<UsuarioRepository>();val red=mockk<NetworkModule>()
  every{app.usuarios} returns usuarios;every{app.red} returns red;every{red.usuariosRemotos} returns true;every{red.cuentas()} returns cuentas
  coEvery{usuarios.registrar(any(),any(),any(),any())} returns null
  return RegistroViewModel(app).also {v->mapOf("nombre" to "Alumno Prueba","correo" to "alumno@test.cl","telefono" to "912345678","clave" to "Martini2026","repetida" to "Martini2026").forEach{(c,d)->v.cambiar(c,d)}}
 }
 @Test fun cuentaCreadaEsperaQueSeGuardeElCodigo()=runTest {
  val cuentas=mockk<CuentaRepository>();val codigo="ab".repeat(24);coEvery{cuentas.generar("Martini2026")} returns codigo
  val vm=preparar(cuentas);vm.registrar();advanceUntilIdle()
  assertTrue(vm.estado.value.cuentaCreada);assertFalse(vm.estado.value.exitoso);assertEquals(codigo,vm.estado.value.codigoRecuperacion);assertEquals("",vm.estado.value.clave)
  vm.aceptarCodigo();assertTrue(vm.estado.value.exitoso);assertNull(vm.estado.value.codigoRecuperacion);assertFalse(vm.estado.value.cuentaCreada)
 }
 @Test fun falloDelCodigoNoDeshaceLaCuentaYaCreada()=runTest {
  val cuentas=mockk<CuentaRepository>();coEvery{cuentas.generar(any())} throws ErrorRemoto("Sin conexión")
  val vm=preparar(cuentas);vm.registrar();advanceUntilIdle()
  assertTrue(vm.estado.value.cuentaCreada);assertNull(vm.estado.value.codigoRecuperacion);assertFalse(vm.estado.value.cargando)
  vm.aceptarCodigo();assertTrue(vm.estado.value.exitoso)
 }
}
