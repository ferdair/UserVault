# 📋 Prueba Técnica – Desarrollo de Aplicación iOS
> **Contexto:** Desarrollar una aplicación de gestión de usuarios (listar, agregar, editar y eliminar) con integración a API y persistencia local.

---

## 1. Stack Tecnológico

| Componente | Tecnología |
|---|---|
| **Lenguaje** | Swift |
| **Arquitectura** | MVVM + C (Coordinators) |
| **UI** | SwiftUI |
| **Persistencia** | RealmSwift ([realm/realm-swift](https://github.com/realm/realm-swift)) |
| **Consumo de API** | Alamofire |
| **Manejo de Errores** | Implementar manejo de errores adecuado |
| **Versiones Soportadas** | iOS 15+ |
| **Multi Idioma** | Español / Inglés |

---

## 2. Pantallas Requeridas

### 2.1 Lista de Usuarios
- Obtener lista desde: `https://jsonplaceholder.typicode.com/users`
- Mostrar por cada usuario:
  - `userName`
  - Nombre completo
  - Teléfono
  - Email
  - Ciudad
- Al tocar un usuario → navegar a pantalla de Detalle

---

### 2.2 Detalle del Usuario
- Mostrar **información completa** del usuario
- Mostrar **imagen de perfil por defecto**
- Permitir **editar** nombre y email
- Guardar cambios en **persistencia local (Realm)**

---

### 2.3 Creación de Usuario
- Formulario con los campos:
  - Nombre
  - Email
  - Teléfono
- **Validaciones:**
  - Email con formato válido
  - Campos no vacíos
  - Funciones de validación **reutilizables**
- Guardar usuario localmente y **actualizar la lista**
- Botón para **obtener ubicación actual** (ver sección Core Location)

---

### 2.4 Eliminar Usuario
- Opción para eliminar usuarios de la lista
- **Eliminado lógico:** no eliminar físicamente de la API, solo ocultar de la lista local
- Eliminar también de la **persistencia local (Realm)**

---

## 3. Requerimientos Técnicos

### 3.1 Validaciones
- Funciones de validación **reutilizables** para los diferentes campos del formulario

### 3.2 Concurrencia
- Usar **`async/await`** o **Combine** para manejo de operaciones asíncronas

### 3.3 Core Location – Ubicación del Usuario
- Manejo de **permisos de ubicación**
- Soporte para actualizaciones de ubicación **en segundo plano**
- Usar **Core Location** para capturar latitud y longitud
- En pantalla de Creación: botón que abre un **popup** mostrando latitud y longitud actuales

---

## 4. Criterios de Evaluación

| Criterio | Descripción |
|---|---|
| ✅ Código limpio | Principios SOLID y buenas prácticas |
| ✅ MVVM correcto | Separación clara de responsabilidades |
| ✅ Consumo de API | Caché y manejo de errores eficiente |
| ✅ Persistencia | Uso adecuado de Realm |
| ✅ UI | Funcional y bien organizada |
| ✅ Concurrencia | Uso correcto de async/await o Combine |
| ⭐ Unit Tests | Opcional pero recomendado |

---

## 5. Entrega

- **Plazo:** 12 horas desde la recepción de la prueba
- **Formato:** Repositorio **público en GitHub** + enviar el link
- **README obligatorio** con:
  - Introducción del proyecto
  - Explicación detallada de la implementación
  - Decisiones técnicas tomadas
  - Configuraciones necesarias para correr el proyecto

---

## 6. Notas Importantes

> ⏱ **El límite de 12 horas es intencional** — evalúa la capacidad de priorizar y entregar una solución funcional en tiempo acotado.

- Se permite **entrega parcial** siempre que las funcionalidades estén correctamente implementadas y documentadas
- Se valorará la **justificación de decisiones técnicas** y la priorización dentro del tiempo disponible
- Se valorará el **uso adecuado de Git** (commits descriptivos, estructura de ramas)

---

## 7. API Reference

```
GET https://jsonplaceholder.typicode.com/users
```

**Respuesta (campos relevantes):**
```json
{
  "id": 1,
  "name": "Leanne Graham",
  "username": "Bret",
  "email": "Sincere@april.biz",
  "phone": "1-770-736-0988 x56442",
  "address": {
    "city": "Gwenborough"
  }
}
```

---

## 8. Prioridad de Implementación (sugerida para las 12h)

```
ALTA    → Lista de usuarios + API + Realm
ALTA    → Detalle + edición local
ALTA    → Creación + validaciones
ALTA    → Eliminado lógico
MEDIA   → Core Location + popup
MEDIA   → Multi idioma (ES/EN)
BAJA    → Unit Tests
```
