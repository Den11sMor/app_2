package com.mastermartini.app.ui.viewmodels
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.mastermartini.app.data.repository.*
import com.mastermartini.app.data.remote.dto.UsuarioDto
import com.mastermartini.app.domain.model.RolUsuario
import kotlinx.coroutines.*
import kotlinx.coroutines.flow.*
data class CuentaEstado(val rol:RolUsuario=RolUsuario.ESTUDIANTE,val usuarios:List<UsuarioDto> = emptyList(),val ocupado:Boolean=false,val mensaje:String?=null,val codigo:String?=null,val clave:String="",val errorClave:String?=null)
class CuentaViewModel(private val repo: CuentaRepository): ViewModel() {
 private val _estado=MutableStateFlow(CuentaEstado());val estado=_estado.asStateFlow()
 init { actualizar() }
 fun clave(valor:String){_estado.update {it.copy(clave=valor,errorClave=null,mensaje=null)}}
 fun ocultarCodigo(){_estado.update {it.copy(codigo=null)}}
 fun actualizar()=operar {
  val p=repo.perfil();val rol=RolUsuario.desde(p.rol)
  val usuarios=if(rol==RolUsuario.ADMINISTRADOR)repo.usuarios() else emptyList()
  _estado.update {it.copy(rol=rol,usuarios=usuarios)}
 }
 fun generar() {
  val clave=_estado.value.clave
  if(clave.isBlank()){_estado.update {it.copy(errorClave="Ingresa tu contraseña actual")};return}
  operar {val codigo=repo.generar(clave);_estado.update {it.copy(codigo=codigo,clave="",mensaje=null)}}
 }
 fun cambiarRol(id:Long,rol:RolUsuario)=operar {
  repo.cambiarRol(id,rol.name)
  val usuarios=repo.usuarios()
  _estado.update {it.copy(usuarios=usuarios,mensaje="Rol actualizado. Esa cuenta debe iniciar sesión nuevamente.")}
 }
 private fun operar(accion:suspend ()->Unit) {
  if(_estado.value.ocupado)return
  _estado.update {it.copy(ocupado=true,mensaje=null)}
  viewModelScope.launch {
   try {accion()}
   catch(e:CancellationException){throw e}
   catch(e:ErrorRemoto){_estado.update {it.copy(mensaje=e.message)}}
   catch(e:Exception){_estado.update {it.copy(mensaje="No se pudo completar la operación")}}
   finally {_estado.update {it.copy(ocupado=false)}}
  }
 }
}
