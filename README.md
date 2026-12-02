# Paw Portal Móvil 🐾

## ¿De qué trata nuestro proyecto?

Paw Portal Móvil es una aplicación que desarrollamos con Flutter para facilitar el manejo de la información de las mascotas y las citas de una veterinaria.

Con nuestra aplicación, los tutores pueden crear una cuenta, iniciar sesión, registrar a sus mascotas, consultar y modificar sus datos, además de agendar y revisar sus citas veterinarias. También contamos con una pantalla principal donde se muestra información relacionada con la atención de las mascotas.

## ¿Qué tiene nuestra aplicación?

Nuestra aplicación cuenta con un inicio de sesión y registro de usuarios. Después de ingresar, se muestra la pantalla principal desde donde se puede acceder a las diferentes secciones.

En la sección de mascotas se pueden registrar nuevos animales, consultar su información, editar sus datos y eliminarlos. En la sección de citas se pueden agendar y consultar las citas veterinarias. También tenemos una pantalla de perfil donde se muestra la información del tutor.

## Herramientas que utilizamos

Para desarrollar Paw Portal Móvil utilizamos Flutter y Dart. Para el diseño de las pantallas trabajamos con Material Design 3.

También utilizamos HTTP para conectar la aplicación con el backend y JSON para enviar y recibir la información. Para guardar nuestro código y trabajar con los cambios del proyecto utilizamos Git y GitHub.

## Organización de nuestro proyecto

Organizamos los archivos en diferentes carpetas para tener todo más ordenado y encontrar fácilmente el código que necesitamos.

```text
lib/
├── main.dart
├── models/
│   ├── cita_model.dart
│   └── mascota_model.dart
├── screens/
│   ├── login_screen.dart
│   ├── home_screen.dart
│   ├── citas_screen.dart
│   ├── mascotas_screen.dart
│   ├── perfil_screen.dart
│   └── splash_screen.dart
├── services/
│   └── api_service.dart
├── utils/
│   ├── sesion_usuario.dart
│   └── tips_favoritos.dart
└── widgets/
```

En models tenemos los archivos donde definimos los datos de las mascotas y las citas. En screens guardamos las pantallas de la aplicación, mientras que en services tenemos el archivo que se encarga de realizar las peticiones al backend.

En utils tenemos archivos que nos ayudan a manejar la sesión del usuario y otras funciones. Por último, en widgets guardamos los componentes visuales que utilizamos en diferentes partes de la aplicación.

## Requisitos para ejecutar el proyecto

Para poder utilizar la aplicación necesitamos tener instalado Flutter y Dart, además de Visual Studio Code o Android Studio.

También necesitamos un emulador o dispositivo Android y tener descargado y funcionando el backend de Paw Portal, ya que la aplicación móvil necesita conectarse con él para consultar y guardar la información.

## Instalación de la aplicación

Primero descargamos el proyecto desde GitHub utilizando el siguiente comando:

```bash
git clone https://github.com/melinagalvezsos35-cmyk/Paw-PortalMovil.git
```

Después entramos a la carpeta del proyecto:

```bash
cd Paw-PortalMovil
```

Una vez dentro, instalamos las dependencias necesarias con:

```bash
flutter pub get
```

## Cómo ejecutar Paw Portal Móvil

Antes de ejecutar nuestra aplicación móvil, primero debemos abrir el proyecto del backend, ya que este se encarga de procesar las solicitudes y conectar la aplicación con la base de datos.

Para iniciar el backend, descargamos el repositorio, lo abrimos en Visual Studio Code y entramos a la carpeta correspondiente. Después abrimos una terminal y ejecutamos el comando de inicio configurado en el proyecto.

Es importante dejar abierta esa terminal mientras utilizamos Paw Portal Móvil, porque el servidor debe permanecer funcionando para que la aplicación pueda comunicarse con él.

Cuando el backend ya esté funcionando, abrimos el proyecto Paw Portal Móvil en otra ventana de Visual Studio Code y verificamos que la dirección de la API sea la correcta según el dispositivo o emulador que estemos utilizando.

Por último, ejecutamos la aplicación con:

```bash
flutter run
```

## Backend

Nuestro backend se encuentra en un repositorio separado del proyecto móvil. Es el encargado de recibir las solicitudes de la aplicación, procesar la información y comunicarse con la base de datos.

El repositorio se encuentra en el siguiente enlace:

https://github.com/melinagalvezsos35-cmyk/Paw-Portal

## Repositorio de Paw Portal Móvil

Aquí se encuentra el código de nuestra aplicación móvil:

https://github.com/melinagalvezsos35-cmyk/Paw-PortalMovil

