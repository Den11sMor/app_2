package com.mastermartini.app.utils
object ValidacionesRecuperacion {
 fun validar(correo: String, codigo: String, clave: String, repetida: String): Map<String,String> {
  val errores=linkedMapOf<String,String>()
  Validaciones.correo(correo)?.let {errores["correo"]=it}
  if(!Regex("[a-fA-F0-9]{48}").matches(codigo.replace(" ", "").replace("-", ""))) errores["codigo"]="Ingresa las 48 letras y números de tu código personal"
  Validaciones.clave(clave)?.let {errores["clave"]=it}
  Validaciones.confirmacion(clave,repetida)?.let {errores["repetida"]=it}
  return errores
 }
}
