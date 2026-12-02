# Paw Portal Móvil (`pawportal_movil`)

Aplicación móvil multiplataforma desarrollada en **Flutter** con diseño **Material 3** para la gestión integral de mascotas y citas veterinarias. Forma parte del ecosistema **Paw Portal**, sincronizándose en tiempo real con el panel administrativo web y una API RESTful respaldada por MySQL.

---

## Arquitectura y Estructura del Proyecto

El proyecto sigue una separación clara de responsabilidades por carpetas dentro de `lib/`:

```text
lib/
├── main.dart                  # Punto de entrada y configuración del tema Material 3 (#0B6E5C)
├── models/                    # Modelos de datos con serialización JSON (fromJson / toJson)
│   ├── cita_model.dart
│   └── mascota_model.dart
├── screens/                   # Pantallas principales de la aplicación
│   ├── login_screen.dart      # Autenticación y registro de nuevos tutores
│   ├── home_screen.dart       # Dashboard principal, próxima cita y salud preventiva
│   ├── citas_screen.dart      # Agendamiento, consulta y gestión de citas
│   ├── mascotas_screen.dart   # Expediente digital y registro de mascotas
│   └── perfil_screen.dart     # Configuración de cuenta y preferencias
├── services/                  # Capa de comunicación HTTP con la API REST
│   └── api_service.dart
├── utils/                     # Manejo de sesión activa del tutor
│   └── sesion_usuario.dart
└── widgets/                   # Componentes visuales reutilizables
    ├── paw_header.dart
    └── paw_ui.dart
    