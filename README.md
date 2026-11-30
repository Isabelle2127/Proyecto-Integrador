# Sistema de Gestión de Biblioteca Digital en Dart

Proyecto integrador de **Algoritmos y Estructuras de Datos**. Es una aplicación de consola que administra libros, usuarios, préstamos, devoluciones y listas de espera. El código implementa manualmente los algoritmos principales para que su funcionamiento pueda explicarse durante la presentación.

## Requisitos

- Dart SDK 3.0 o posterior.
- Una terminal ubicada en la carpeta del proyecto.

## Ejecución

```bash
dart pub get
dart run bin/main.dart
```

La opción `18` del menú ejecuta una demostración completa. También puede iniciarse directamente:

```bash
dart run bin/main.dart --demo
```

Para ejecutar las pruebas funcionales sin paquetes adicionales:

```bash
dart run bin/self_test.dart
```

## Funcionalidades

- Registrar, consultar, mostrar y eliminar libros.
- Registrar usuarios.
- Buscar por título de forma secuencial y binaria.
- Buscar rápidamente por ISBN mediante una tabla hash propia.
- Ordenar con burbuja por título e inserción por año.
- Registrar préstamos y devoluciones.
- Atender una lista de espera FIFO con `Queue`.
- Guardar movimientos recientes en una pila con `List`.
- Insertar, buscar, eliminar y recorrer libros en un ABB.
- Demostrar una rotación de un árbol AVL.
- Representar libros relacionados con un grafo de lista de adyacencia.
- Usar recursividad en la búsqueda binaria y los recorridos del ABB.

## Organización

| Archivo | Responsabilidad |
|---|---|
| `bin/main.dart` | Menú y demostración automática |
| `bin/self_test.dart` | 15 pruebas funcionales |
| `lib/models.dart` | Libro, usuario y préstamo |
| `lib/algorithms.dart` | Búsquedas y ordenamientos |
| `lib/book_hash_table.dart` | Tabla hash con encadenamiento |
| `lib/book_bst.dart` | Árbol binario de búsqueda |
| `lib/avl_tree.dart` | Demostración de balanceo AVL |
| `lib/book_graph.dart` | Grafo mediante lista de adyacencia |
| `lib/library_system.dart` | Reglas de negocio e integración |
| `docs/informe.md` | Informe completo editable |

## Decisiones que se deben poder explicar

- La pila usa LIFO porque el último movimiento es el primero que se retira.
- La cola usa FIFO porque los usuarios deben ser atendidos por orden de llegada.
- La búsqueda binaria divide el intervalo, pero necesita datos ordenados.
- La tabla hash transforma el ISBN en una posición y resuelve colisiones con listas.
- El ABB mantiene ISBN menores a la izquierda y mayores a la derecha.
- El AVL realiza rotaciones para evitar que el árbol se convierta en una lista.
- El grafo representa relaciones de muchos a muchos entre libros.

