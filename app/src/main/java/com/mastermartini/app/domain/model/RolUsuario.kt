package com.mastermartini.app.domain.model
enum class RolUsuario(val etiqueta: String) {
 ADMINISTRADOR("Administrador"), INSTRUCTOR("Instructor"), EDITOR("Editor de recetas"), ESTUDIANTE("Estudiante");
 fun puedeEditar(tipo: String): Boolean = this == ADMINISTRADOR ||
  (this == INSTRUCTOR && tipo in setOf("Curso", "Video")) || (this == EDITOR && tipo == "Receta")
 companion object { fun desde(valor: String?): RolUsuario = entries.firstOrNull { it.name == valor } ?: ESTUDIANTE }
}
