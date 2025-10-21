defVar → tipo listaVar ;

# Analizador Léxico y Sintáctico con Árbol Sintáctico (JavaScript)

Proyecto educativo para la materia "Seminario de Solución de Problemas de Traductores de Lenguajes II". Implementa en **HTML + CSS + JavaScript puro** un analizador léxico y un **parser recursivo descendente** que construye y visualiza el **Árbol Sintáctico Abstracto (AST)**, junto con derivaciones y utilidades de exploración.

> Todo el proyecto vive en un único archivo `index.html` (sin dependencias externas). Abre y usa.

---

## 🧭 Índice

- [Características](#-características)
- [Demo rápida](#-demo-rápida)
- [Requisitos](#-requisitos)
- [Guía paso a paso](#-guía-paso-a-paso)
- [Interfaz de usuario](#-interfaz-de-usuario)
- [Arquitectura y funcionamiento](#-arquitectura-y-funcionamiento)
- [Especificación léxica](#-especificación-léxica)
- [Gramática](#-gramática)
- [Ejemplo práctico](#-ejemplo-práctico)
- [Exportaciones](#-exportaciones)
- [Atajos de teclado](#-atajos-de-teclado)
- [Solución de problemas](#-solución-de-problemas)
- [Rendimiento y límites](#-rendimiento-y-límites)
- [Publicación (GitHub Pages)](#-publicación-github-pages)
- [Roadmap](#-roadmap)
- [Licencia y créditos](#-licencia-y-créditos)

---

## 🚀 Características

- Lexer manual basado en expresiones regulares (con reporte de errores léxicos).
- Parser recursivo descendente con niveles de precedencia: OR → AND → Igualdad → Relacional → Aditiva → Multiplicativa → Unaria → Término.
- Construcción de AST y visualización en árbol, interactivo: expandir/colapsar, profundidad configurable, auto-scroll.
- Derivaciones (historial de reglas) + resumen sintáctico en el mismo panel del árbol.
- Exportaciones: AST a JSON y tokens a CSV.
- UI en una sola página, sin frameworks.

---

## ⚡ Demo rápida

1. Abre `index.html` en tu navegador.
2. Pulsa "Analizar".
3. Explora tokens, árbol y derivaciones.

Capturas de referencia:

![Vista principal](docs/01-home.png)
![Tokens](docs/02-tokens.png)
![Árbol sintáctico](docs/03-tree.png)
![Derivaciones](docs/04-derivaciones.png)

> Si aún no cuentas con imágenes, crea la carpeta `docs/` y guarda tus capturas con esos nombres (o cambia las rutas en este README).

---

## 🧰 Requisitos

- Navegador moderno (Chrome, Edge, Firefox, Safari).
- No requiere instalación ni servidor; funciona con doble clic.

---

## 🧪 Guía paso a paso

1. Abre `index.html`.  
   ![Abrir archivo](docs/05-abrir.png)
2. Revisa el código de ejemplo precargado en el editor.  
   ![Código de ejemplo](docs/06-codigo-ejemplo.png)
3. Haz clic en el botón "Analizar".  
   ![Botón Analizar](docs/07-analizar.png)
4. Observa los resultados:
   - Panel de Tokens (lista ordenada de lexemas).
   - Panel del Árbol (estructura jerárquica del AST).
   - Resumen sintáctico/derivaciones en el panel del árbol.  
     ![Resultados](docs/08-resultados.png)
5. Usa la barra del árbol para: Expandir/Colapsar, ajustar Profundidad, exportar JSON/CSV, activar/desactivar AutoScroll.  
   ![Barra del Árbol](docs/09-toolbar.png)

---

## 🖥️ Interfaz de usuario

La pantalla se divide en paneles:

1. Editor de código fuente.
2. Tokens (tabla con tipo, lexema, posición).
3. Árbol sintáctico (navegable) + resumen inline de derivaciones.

Detalles del Árbol:

- Clic en el nombre del nodo → alterna expandir/colapsar.
- "Expandir"/"Colapsar" (botones) → afecta todo el árbol.
- "Profundidad" → oculta niveles por debajo del N seleccionado.
- "JSON"/"CSV" → descarga el AST o la lista de tokens.
- "AutoScroll" → centra el árbol tras analizar.

![Interfaz completa](docs/10-ui.png)

---

## 🏛️ Arquitectura y funcionamiento

```mermaid
flowchart TD
  A[Fuente] --> B[Lexer]
  B -->|Tokens| C[Parser]
  C -->|Errores| E[Reporte]
  C -->|AST| D[Render Árbol]
  D --> F[Export JSON]
  B --> G[Export Tokens CSV]
```

### Lexer

- Recorre el texto aplicando patrones en orden de prioridad (tipos antes que reservadas para clasificar `int|float|string|void` como `tipo`).
- Ignora espacios y comentarios, pero mantiene número de línea y columna.
- Registra errores léxicos cuando un símbolo no coincide con ningún patrón.

### Parser

- Implementación recursiva con funciones por precedencia: `expOr → expAnd → expIgual → expRel → expAdd → expMul → expUnary → termino`.
- Soporta llamadas a función, parámetros, bloques, sentencias, return, while, if/else.
- Construye nodos AST con hijos ordenados y etiqueta clara.

### Derivaciones

- Registra una traza de reglas aplicadas para auditar el recorrido sintáctico.

---

## 🔤 Especificación léxica

| Tipo              | Patrón                   | Ejemplos     |
| ----------------- | ------------------------ | ------------ | -------------------- | ------ | ---------- | ---- | ------ | ---------- |
| tipo              | `int                     | float        | string               | void`  | int, float |
| palabra reservada | `if                      | else         | while                | return | for        | read | write` | if, return |
| id                | `[a-zA-Z_][a-zA-Z0-9_]*` | suma, x1     |
| número            | `\d+(?:\.\d+)?`          | 10, 3.14     |
| string            | `"([^"\\]                | \\.)\*"`     | "hola"               |
| operadores        | `+ - \* / &&             |              | == != < <= > >= = !` | >=, && |
| separadores       | `, ; ( ) { }`            | ;, {         |
| espacios          | `[\s\r\n\t]+`            | (ignorado)   |
| comentario línea  | `//.*`                   | // nota      |
| comentario bloque | `/\*[\s\S]*?\*/`         | /_ bloque _/ |

Errores léxicos: cualquier símbolo que no coincide con los anteriores.

---

## 📐 Gramática

La gramática se adapta para recursión descendente (sin recursión izquierda directa). Fragmento relevante:

```
programa       → definiciones
definiciones   → definicion definiciones | ε
definicion     → defVar | defFunc
defVar         → tipo listaVar ;
listaVar       → id restoVars
restoVars      → , id restoVars | ε
defFunc        → tipo id ( parametros? ) bloqFunc
parametros     → tipo id masParam
masParam       → , tipo id masParam | ε
bloqFunc       → { defLocales sentencias }
# ... (bloques, sentencias, expresiones, etc.)
expresion      → expOr
expOr          → expAnd ( '||' expAnd )*
expAnd         → expIgual ( '&&' expIgual )*
expIgual       → expRel ( ( '==' | '!=' ) expRel )*
expRel         → expAdd ( ( '<' | '>' | '<=' | '>=' ) expAdd )*
expAdd         → expMul ( ( '+' | '-' ) expMul )*
expMul         → expUnary ( ( '*' | '/' ) expUnary )*
expUnary       → ( '!' | '-' ) expUnary | termino
termino        → número | id llamada? | string | '(' expresion ')'
llamada        → '(' argumentos? ')'
```

---

## 🧪 Ejemplo práctico

Código de entrada:

```c
int suma(int a, int b){
  int r; r = a + b; return r;
}

int main(){
  int x; x = suma(2, 3);
  write(x);
}
```

Resultado esperado (referencia visual):

![Ejemplo: árbol](docs/11-ejemplo-arbol.png)
![Ejemplo: tokens](docs/12-ejemplo-tokens.png)

---

## 📤 Exportaciones

- AST → `parse_tree.json`: estructura recursiva con `label`, `token?`, `children[]`.
- Tokens → `tokens.csv`: columnas `lexema,tipo,linea,columna`.

Ejemplo de nodo AST (JSON):

```json
{
  "label": "defFunc",
  "children": [
    { "label": "tipo", "token": "int" },
    { "label": "id", "token": "suma" },
    {
      "label": "parametros",
      "children": [
        /* ... */
      ]
    },
    {
      "label": "bloqFunc",
      "children": [
        /* ... */
      ]
    }
  ]
}
```

---

## ⌨️ Atajos de teclado

- `Ctrl + Enter`: ejecutar análisis (si está habilitado en tu versión).

---

## 🧰 Solución de problemas

- Árbol vacío: primero corrige los errores léxicos (panel de errores).
- `int` se clasifica como `id`: prioriza tipos sobre reservadas en el lexer (ya implementado).
- El análisis no termina: verifica que siempre avances el índice de tokens en cada rama del parser.
- Expandir/Colapsar no responde: asegúrate de hacer clic en la etiqueta del nodo, no en el espacio en blanco.

---

## ⚙️ Rendimiento y límites

- Para entradas muy largas, usa el control de "Profundidad" para limitar la visualización y mejorar la fluidez.
- El árbol puede crecer rápidamente; considera colapsar nodos por niveles.

---

## 🌐 Publicación (GitHub Pages)

1. Sube el repo a GitHub.
2. Settings → Pages → Source: `main` / root.
3. Espera 1–2 minutos y abre la URL de Pages.

> Tip: al estar todo en `index.html`, se muestra directamente.

---

## 🗺️ Roadmap

- [ ] Tabla de símbolos y validaciones semánticas.
- [ ] Verificación de tipos básica.
- [ ] Resaltado por tipo de nodo en el árbol.
- [ ] Búsqueda de nodos por texto.
- [ ] Minimap de derivaciones.

---

## 📄 Licencia y créditos

Uso académico. Añade una licencia formal (MIT/Apache) si lo publicas abiertamente.  
Autor: Personaliza con tu nombre y matrícula.

---

## 📦 Estructura del proyecto

```
├── index.html   # Aplicación completa (HTML + CSS + JS)
└── README.md    # Este documento
```

> Recomendado: crea la carpeta `docs/` para tus capturas:

```
docs/
  01-home.png
  02-tokens.png
  03-tree.png
  04-derivaciones.png
  05-abrir.png
  06-codigo-ejemplo.png
  07-analizar.png
  08-resultados.png
  09-toolbar.png
  10-ui.png
  11-ejemplo-arbol.png
  12-ejemplo-tokens.png
```
