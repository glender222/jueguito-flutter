# Guía de API para Desarrolladores de Flutter

¡Hola, dev de Flutter! Esta guía te mostrará cómo conectar tu juego con el backend de NestJS para guardar y gestionar las partidas de los jugadores.

## 1. Configuración Inicial en tu Proyecto Flutter

### URL Base de la API
La URL base para todas las peticiones es la dirección donde se está ejecutando el backend. Por defecto, en un entorno de desarrollo local, será:
```
http://localhost:3000
```
Asegúrate de reemplazar `localhost` por la IP correspondiente si pruebas en un dispositivo físico (p. ej., `http://192.168.1.100:3000`).

### Dependencia Recomendada
Para realizar las peticiones HTTP, te recomendamos usar el paquete `http`. Añádelo a tu `pubspec.yaml`:
```yaml
dependencies:
  http: ^1.2.1 # O la versión más reciente
```
Y no olvides importarlo en tus archivos Dart:
```dart
import 'package:http/http.dart' as http;
import 'dart:convert';
```

### Modelo de Datos en Dart
Es una buena práctica crear una clase en Dart que represente los datos de una partida. Esto te facilitará la serialización y deserialización del JSON.

```dart
class Partida {
  final int id;
  final String jugadorId;
  final int nivel;
  final int puntos;
  final int tiempo;
  final List<dynamic> inventario;
  final String estado; // 'activa' o 'pausada'
  final DateTime createdAt;
  final DateTime updatedAt;

  Partida({
    required this.id,
    required this.jugadorId,
    required this.nivel,
    required this.puntos,
    required this.tiempo,
    required this.inventario,
    required this.estado,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Partida.fromJson(Map<String, dynamic> json) {
    return Partida(
      id: json['id'],
      jugadorId: json['jugadorId'],
      nivel: json['nivel'],
      puntos: json['puntos'],
      tiempo: json['tiempo'],
      inventario: json['inventario'],
      estado: json['estado'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
```

---

## 2. Guía de Endpoints

### ⚙️ Operaciones Básicas del CRUD

#### 1. Crear una Nueva Partida
Inicia una nueva partida para un jugador. Ideal para cuando el jugador empieza un nuevo juego.

- **Método:** `POST`
- **Endpoint:** `/partidas`
- **Body (JSON):**
  ```json
  {
    "jugadorId": "ID_UNICO_DEL_JUGADOR"
  }
  ```
- **Respuesta (JSON):** La partida recién creada.

**Ejemplo en Dart:**
```dart
Future<Partida?> crearPartida(String jugadorId) async {
  final url = Uri.parse('http://localhost:3000/partidas');
  final response = await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: json.encode({'jugadorId': jugadorId}),
  );

  if (response.statusCode == 201) { // 201 Created
    return Partida.fromJson(json.decode(response.body));
  } else {
    // Manejar el error
    print('Error al crear la partida: ${response.body}');
    return null;
  }
}
```

#### 2. Obtener las Partidas de un Jugador
Lista todas las partidas guardadas para un `jugadorId` específico.

- **Método:** `GET`
- **Endpoint:** `/partidas?jugadorId=ID_UNICO_DEL_JUGADOR`
- **Respuesta (JSON):** Una lista de partidas.

**Ejemplo en Dart:**
```dart
Future<List<Partida>> obtenerPartidas(String jugadorId) async {
  final url = Uri.parse('http://localhost:3000/partidas?jugadorId=$jugadorId');
  final response = await http.get(url);

  if (response.statusCode == 200) {
    List<dynamic> body = json.decode(response.body);
    return body.map((dynamic item) => Partida.fromJson(item)).toList();
  } else {
    print('Error al obtener las partidas: ${response.body}');
    return [];
  }
}
```

#### 3. Actualizar el Progreso de una Partida
Guarda los cambios en una partida existente (nivel, puntos, etc.).

- **Método:** `PATCH`
- **Endpoint:** `/partidas/:id` (reemplaza `:id` con el ID de la partida)
- **Body (JSON):** Envía solo los campos que quieres actualizar.
  ```json
  {
    "puntos": 5000,
    "nivel": 3,
    "inventario": [{"item": "escudo", "nivel": 2}]
  }
  ```
- **Respuesta (JSON):** La partida actualizada.

**Ejemplo en Dart:**
```dart
Future<Partida?> actualizarPartida(int partidaId, Map<String, dynamic> datos) async {
  final url = Uri.parse('http://localhost:3000/partidas/$partidaId');
  final response = await http.patch(
    url,
    headers: {'Content-Type': 'application/json'},
    body: json.encode(datos),
  );

  if (response.statusCode == 200) {
    return Partida.fromJson(json.decode(response.body));
  } else {
    print('Error al actualizar la partida: ${response.body}');
    return null;
  }
}
```

#### 4. Eliminar una Partida
Borra permanentemente una partida guardada.

- **Método:** `DELETE`
- **Endpoint:** `/partidas/:id`
- **Respuesta:** No devuelve contenido (código `204 No Content`).

**Ejemplo en Dart:**
```dart
Future<bool> eliminarPartida(int partidaId) async {
  final url = Uri.parse('http://localhost:3000/partidas/$partidaId');
  final response = await http.delete(url);

  return response.statusCode == 204;
}
```

---

### 🔧 Funcionalidades Complementarias

#### 5. Pausar / Reanudar una Partida
Cambia el estado de la partida entre `activa` y `pausada`.

- **Pausar:** `PATCH /partidas/:id/pausar`
- **Reanudar:** `PATCH /partidas/:id/reanudar`
- **Respuesta (JSON):** La partida con su estado actualizado.

**Ejemplo en Dart (Pausar):**
```dart
Future<Partida?> pausarPartida(int partidaId) async {
  final url = Uri.parse('http://localhost:3000/partidas/$partidaId/pausar');
  final response = await http.patch(url);

  if (response.statusCode == 200) {
    return Partida.fromJson(json.decode(response.body));
  }
  return null;
}
```

#### 6. Guardar y Restaurar Checkpoint
Permite guardar una copia de seguridad del progreso y recuperarla más tarde.

- **Guardar Checkpoint:** `POST /partidas/:id/checkpoint`
- **Restaurar desde Checkpoint:** `POST /partidas/:id/restaurar`
- **Respuesta (JSON):** La partida actualizada.

**Ejemplo en Dart (Guardar Checkpoint):**
```dart
Future<Partida?> guardarCheckpoint(int partidaId) async {
  final url = Uri.parse('http://localhost:3000/partidas/$partidaId/checkpoint');
  final response = await http.post(url);

  if (response.statusCode == 200) {
    return Partida.fromJson(json.decode(response.body));
  }
  return null;
}
```

#### 7. Obtener el Ranking
Devuelve una lista con las 10 mejores partidas, ordenadas por puntuación.

- **Método:** `GET`
- **Endpoint:** `/partidas/top`
- **Respuesta (JSON):** Una lista de hasta 10 partidas.

**Ejemplo en Dart:**
```dart
Future<List<Partida>> obtenerRanking() async {
  final url = Uri.parse('http://localhost:3000/partidas/top');
  final response = await http.get(url);

  if (response.statusCode == 200) {
    List<dynamic> body = json.decode(response.body);
    return body.map((dynamic item) => Partida.fromJson(item)).toList();
  } else {
    return [];
  }
}
```
