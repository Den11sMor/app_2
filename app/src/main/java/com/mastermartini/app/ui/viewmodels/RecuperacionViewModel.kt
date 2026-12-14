package com.mastermartini.app.ui.viewmodels
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.mastermartini.app.data.repository.CuentaRepository
import com.mastermartini.app.data.repository.ErrorRemoto
import com.mastermartini.app.utils.ValidacionesRecuperacion
import kotlinx.coroutines.*
import kotlinx.coroutines.flow.*
data class RecuperacionEstado(val correo:String="",val codigo:String="",val clave:String="",val repetida:String="",val errores:Map<String,String> = emptyMap(),val ocupado:Boolean=false,val mensaje:String?=null,val listo:Boolean=false)
class RecuperacionViewModel(private val repo: CuentaRepository): ViewModel() {
 private val _estado=MutableStateFlow(RecuperacionEstado());val estado=_estado.asStateFlow()
 fun cambiar(campo:String,valor:String) { _estado.update {
  val s=when(campo){"correo"->it.copy(correo=valor);"codigo"->it.copy(codigo=valor);"clave"->it.copy(clave=valor);"repetida"->it.copy(repetida=valor);else->it}
  s.copy(errores=it.errores-campo,mensaje=null)
 } }
 fun recuperar() {
  val s=_estado.value;if(s.ocupado||s.listo)return
  val errores=ValidacionesRecuperacion.validar(s.correo,s.codigo,s.clave,s.repetida)
  _estado.update {it.copy(errores=errores,mensaje=null)};if(errores.isNotEmpty())return
  _estado.update {it.copy(ocupado=true)}
  viewModelScope.launch {
   try { val mensaje=repo.recuperar(s.correo,s.codigo,s.clave);_estado.update {it.copy(listo=true,mensaje=mensaje,codigo="",clave="",repetida="")} }
   catch(e:CancellationException){throw e}
   catch(e:ErrorRemoto){_estado.update {it.copy(mensaje=e.message,errores=e.campos.mapKeys {if(it.key=="password") "clave" else it.key})}}
   catch(e:Exception){_estado.update {it.copy(mensaje="No se pudo recuperar la cuenta. Intenta nuevamente.")}}
   finally{_estado.update {it.copy(ocupado=false)}}
  }
 }
}
