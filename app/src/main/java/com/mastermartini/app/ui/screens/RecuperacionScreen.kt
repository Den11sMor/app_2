package com.mastermartini.app.ui.screens
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.mastermartini.app.MasterMartiniApplication
import com.mastermartini.app.ui.components.*
import com.mastermartini.app.ui.viewmodels.RecuperacionViewModel
@OptIn(ExperimentalMaterial3Api::class)
@Composable fun RecuperacionScreen(volver:()->Unit) {
 val app=LocalContext.current.applicationContext as MasterMartiniApplication
 val vm:RecuperacionViewModel=viewModel(factory=object:ViewModelProvider.Factory{
  @Suppress("UNCHECKED_CAST") override fun <T:ViewModel> create(c:Class<T>):T=RecuperacionViewModel(app.red.cuentas()) as T
 })
 val s by vm.estado.collectAsStateWithLifecycle()
 Scaffold(topBar={TopAppBar(title={Text("Recuperar contraseña")},navigationIcon={IconButton(onClick=volver,enabled=!s.ocupado){Icon(Icons.AutoMirrored.Filled.ArrowBack,"Volver")}})}) {padding->
  Column(Modifier.fillMaxSize().padding(padding).verticalScroll(rememberScrollState()).padding(24.dp),verticalArrangement=Arrangement.spacedBy(16.dp)) {
   Text("Usa el código personal que guardaste en Mi perfil. Necesitas conexión con el servidor.")
   if(s.listo) {
    Text(s.mensaje.orEmpty(),color=MaterialTheme.colorScheme.primary)
    Button(onClick=volver,modifier=Modifier.fillMaxWidth()){Text("Volver a iniciar sesión")}
   } else {
    AppTextField(s.correo,{vm.cambiar("correo",it)},"Correo electrónico",s.errores["correo"],Icons.Default.Email,tipo=KeyboardType.Email,habilitado=!s.ocupado)
    AppTextField(s.codigo,{vm.cambiar("codigo",it)},"Código personal de recuperación",s.errores["codigo"],Icons.Default.Key,habilitado=!s.ocupado)
    AppTextField(s.clave,{vm.cambiar("clave",it)},"Nueva contraseña",s.errores["clave"],Icons.Default.Lock,tipo=KeyboardType.Password,secreto=true,habilitado=!s.ocupado)
    AppTextField(s.repetida,{vm.cambiar("repetida",it)},"Repite la nueva contraseña",s.errores["repetida"],Icons.Default.Lock,tipo=KeyboardType.Password,secreto=true,habilitado=!s.ocupado)
    MensajeError(s.mensaje)
    AppButton("Cambiar contraseña",accion=vm::recuperar,cargando=s.ocupado)
    Text("El código funciona una sola vez. Si no lo guardaste, contacta al administrador para verificar tu identidad; conocer el correo no permite cambiar la contraseña.",style=MaterialTheme.typography.bodySmall)
   }
  }
 }
}
