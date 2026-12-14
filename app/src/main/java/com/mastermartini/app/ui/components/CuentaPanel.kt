package com.mastermartini.app.ui.components
import androidx.compose.foundation.layout.*
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Lock
import androidx.compose.ui.unit.dp
import androidx.lifecycle.*
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.mastermartini.app.MasterMartiniApplication
import com.mastermartini.app.domain.model.RolUsuario
import com.mastermartini.app.ui.viewmodels.CuentaViewModel
@Composable fun CuentaPanel() {
 val contexto=LocalContext.current
 val app=contexto.applicationContext as MasterMartiniApplication
 val alcance=rememberCoroutineScope()
 var mensajeArchivo by remember {mutableStateOf<String?>(null)}
 var codigoArchivo by remember {mutableStateOf<String?>(null)}
 val guardarArchivo=rememberLauncherForActivityResult(ActivityResultContracts.CreateDocument("text/plain")) {uri->
  val codigo=codigoArchivo
  codigoArchivo=null
  if(uri!=null && codigo!=null) alcance.launch {
   mensajeArchivo=try {
    withContext(Dispatchers.IO) {
     val salida=contexto.contentResolver.openOutputStream(uri) ?: error("No se pudo abrir el archivo")
     salida.bufferedWriter(Charsets.UTF_8).use {it.write("Master Martini · Código personal de recuperación\n$codigo\nGuárdalo en privado. Un código nuevo invalida el anterior.\n")}
    }
    "Código guardado en el archivo que elegiste."
   } catch (_:Exception) {"No se pudo guardar el archivo. Puedes copiar el código."}
  }
 }

 val portapapeles=androidx.compose.ui.platform.LocalClipboardManager.current
 if(!app.red.usuariosRemotos){Text("Modo de práctica local. La recuperación y los roles pertenecen a las cuentas del servidor.");return}
 val vm:CuentaViewModel=viewModel(factory=object:ViewModelProvider.Factory{
  @Suppress("UNCHECKED_CAST") override fun <T:ViewModel> create(c:Class<T>):T=CuentaViewModel(app.red.cuentas()) as T
 })
 val s by vm.estado.collectAsStateWithLifecycle()
 var confirmarRol by remember {mutableStateOf<Pair<Long,RolUsuario>?>(null)}
 var seguridad by remember {mutableStateOf(false)}
 var administrar by remember {mutableStateOf(false)}
 ElevatedCard(Modifier.fillMaxWidth()) {
  Column(Modifier.padding(16.dp),verticalArrangement=Arrangement.spacedBy(12.dp)) {
   Text("Cuenta del servidor",style=MaterialTheme.typography.titleLarge)
   Text("Rol: ${s.rol.etiqueta}")
   mensajeArchivo?.let {Text(it)}
   TextButton(onClick={seguridad=!seguridad}){Text("Seguridad y recuperación")}
   if(seguridad) {
   Text("Guarda un código personal antes de olvidar tu contraseña. Al generar otro, el anterior deja de funcionar.")
   AppTextField(s.clave,vm::clave,"Contraseña actual",s.errorClave,Icons.Default.Lock,tipo=KeyboardType.Password,secreto=true,habilitado=!s.ocupado)
   Button(onClick=vm::generar,enabled=!s.ocupado){Text("Generar código de recuperación")}
   }
   s.mensaje?.let {Text(it,color=MaterialTheme.colorScheme.primary)}
   if(s.ocupado)LinearProgressIndicator(Modifier.fillMaxWidth())
   if(s.rol==RolUsuario.ADMINISTRADOR) {
    TextButton(onClick={administrar=!administrar}){Text("Administrar roles")}
    if(administrar) {
    Text("Los cambios cierran las sesiones de esa cuenta. Solo un administrador puede asignar roles.")
    LazyColumn(Modifier.fillMaxWidth().height(320.dp),verticalArrangement=Arrangement.spacedBy(8.dp)) {
    items(s.usuarios,key={it.idUsuario}) {u->
     var menu by remember(u.idUsuario){mutableStateOf(false)}
     Text("${u.nombre} · ${u.correo}")
     Box {
      OutlinedButton(onClick={menu=true},enabled=!s.ocupado){Text("Rol de ${u.nombre}: ${RolUsuario.desde(u.rol).etiqueta}")}
      DropdownMenu(expanded=menu,onDismissRequest={menu=false}) {RolUsuario.entries.forEach {rol->
       DropdownMenuItem(text={Text(rol.etiqueta)},onClick={menu=false;confirmarRol=u.idUsuario to rol})
      }}
     }
    }
    }
    TextButton(onClick=vm::actualizar,enabled=!s.ocupado){Text("Actualizar cuentas")}
    }
   }
  }
 }
 s.codigo?.let {codigo->AlertDialog(onDismissRequest=vm::ocultarCodigo,title={Text("Guarda tu código personal")},text={Column(verticalArrangement=Arrangement.spacedBy(12.dp)){
  Text("Cópialo y guárdalo fuera de la app. No podrás volver a verlo. Será necesario junto a tu correo si olvidas la contraseña.")
  SelectionContainer {Text(codigo.chunked(8).joinToString("-"))}
  TextButton(onClick={codigoArchivo=codigo;guardarArchivo.launch("MasterMartini-codigo-recuperacion.txt")}){Text("Guardar código en un archivo")}
  mensajeArchivo?.let {Text(it)}
  TextButton(onClick={portapapeles.setText(androidx.compose.ui.text.AnnotatedString(codigo.chunked(8).joinToString("-")))}){Text("Copiar código")}
 }},confirmButton={TextButton(onClick=vm::ocultarCodigo){Text("Ya lo guardé")}})}
 confirmarRol?.let {c->AlertDialog(onDismissRequest={confirmarRol=null},title={Text("¿Cambiar el rol?")},text={Text("Se asignará ${c.second.etiqueta} y la cuenta deberá iniciar sesión nuevamente.")},confirmButton={TextButton(onClick={confirmarRol=null;vm.cambiarRol(c.first,c.second)}){Text("Confirmar rol")}},dismissButton={TextButton(onClick={confirmarRol=null}){Text("Cancelar")}})}
}
