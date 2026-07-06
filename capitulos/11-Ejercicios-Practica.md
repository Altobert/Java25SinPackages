# Ejercicios de Práctica — Certificación Java 25

Batería de ejercicios organizada según las mismas secciones del temario (`documentacion-cap-java25.md`).
Cada ejercicio trae su enunciado y, plegada en un bloque `<details>`, una solución comentada para
autoevaluarte sin verla antes de intentarlo.

Tipos de ejercicio que encontrarás:
- **[Predicción]** — indica qué imprime el código o si no compila.
- **[Código]** — escribe una clase/método que cumpla el enunciado.
- **[Depuración]** — encuentra y corrige el error.

---

## 1. Handling Date, Time, Text, Numeric and Boolean Values

### 1.1 [Predicción] Overflow de tipos primitivos
```java
byte b = 120;
b += 10;
System.out.println(b);
```
¿Qué imprime este código? Explica por qué `b += 10` compila aunque `byte b = 120 + 10;` (sin el operador compuesto) no lo haría con un literal `int`.

<details>
<summary>Ver solución</summary>

Imprime `-126`.

`byte` es de 8 bits (rango -128 a 127). `120 + 10 = 130`, que se desborda: `130 - 256 = -126`.
El operador de asignación compuesta (`+=`) inserta un **cast implícito** al tipo de la variable
(equivale a `b = (byte)(b + 10)`), por eso compila aunque trunque datos; en cambio
`byte b = 120 + 10;` con una asignación simple exigiría un cast explícito porque el resultado
de la suma es `int` y no cabe garantizado en `byte`.
</details>

---

### 1.2 [Predicción] Precedencia y cortocircuito
```java
int x = 5;
boolean result = (x++ > 4) || (x++ > 10);
System.out.println(x + " " + result);
```
¿Qué se imprime?

<details>
<summary>Ver solución</summary>

Imprime `6 true`.

`x++ > 4` evalúa `5 > 4` (true) e incrementa `x` a 6. Como el operador `||` hace **cortocircuito**
y el operando izquierdo ya es `true`, el lado derecho (`x++ > 10`) **no se evalúa**, por lo que
`x` no vuelve a incrementarse.
</details>

---

### 1.3 [Predicción] Math API y casting
```java
double d = Math.pow(2, 10);
int i = (int) d / 3;
System.out.println(i);
System.out.println(Math.floorDiv(-7, 2));
System.out.println(-7 % 2);
```

<details>
<summary>Ver solución</summary>

```
341
-4
-1
```

`Math.pow(2,10) = 1024.0`, el cast a `int` da `1024`, y `1024 / 3 = 341` (división entera, se trunca).
`Math.floorDiv(-7, 2)` redondea hacia el infinito negativo → `-4`.
El operador `%` en Java conserva el signo del dividendo → `-7 % 2 = -1`.
</details>

---

### 1.4 [Código] Text blocks
Escribe un text block (`"""`) que represente el siguiente JSON, indentado de forma legible en el código
fuente pero sin indentación extra en el resultado final, y que interpole el valor de una variable
`String nombre = "Ada"` usando `String.format`/`formatted`:

```json
{
  "nombre": "Ada",
  "lenguaje": "Java"
}
```

<details>
<summary>Ver solución</summary>

```java
String nombre = "Ada";
String json = """
    {
      "nombre": "%s",
      "lenguaje": "Java"
    }
    """.formatted(nombre);
System.out.println(json);
```

Puntos clave: el compilador determina el margen de indentación mínimo común de todas las líneas
(incluida la línea de cierre `"""`) y lo elimina; `formatted` es equivalente a
`String.format(json, args)` pero se puede encadenar directamente sobre el text block.
</details>

---

### 1.5 [Predicción] StringBuilder e inmutabilidad de String
```java
String s = "Java";
s.concat(" 25");
StringBuilder sb = new StringBuilder(s);
sb.append(" 25").reverse();
System.out.println(s);
System.out.println(sb);
```

<details>
<summary>Ver solución</summary>

```
Java
52 avaJ
```

`String` es inmutable: `s.concat(" 25")` crea un nuevo objeto que se descarta al no asignarse,
`s` no cambia. `StringBuilder` es mutable: `append` y `reverse` modifican el mismo objeto y sus
llamadas son encadenables porque cada método devuelve `this`.
</details>

---

### 1.6 [Código] Date-Time API con zonas horarias y DST
Escribe código que:
1. Cree un `ZonedDateTime` para `"2026-03-08T01:30:00"` en la zona `"America/Santiago"`.
2. Le sume un `Duration` de 2 horas.
3. Imprima el offset antes y después para verificar si hubo cambio de horario de verano (DST).

<details>
<summary>Ver solución</summary>

```java
ZonedDateTime antes = ZonedDateTime.of(
        LocalDateTime.of(2026, 3, 8, 1, 30, 0),
        ZoneId.of("America/Santiago"));
ZonedDateTime despues = antes.plus(Duration.ofHours(2));

System.out.println(antes + " offset=" + antes.getOffset());
System.out.println(despues + " offset=" + despues.getOffset());
```

Clave conceptual: `Duration` representa tiempo **exacto** en segundos/nanosegundos (usar para
instantes de tiempo real), mientras que `Period` representa cantidades **basadas en calendario**
(años/meses/días). Sumar una `Duration` a un `ZonedDateTime` respeta los saltos de DST: si el reloj
avanza una hora esa noche, el offset después del salto será distinto y la hora local puede "saltarse"
una hora, aunque el `Instant` subyacente avance exactamente 2 horas.
</details>

---

### 1.7 [Depuración] Wrapper vs primitivo
```java
Integer a = 127;
Integer b = 127;
Integer c = 200;
Integer d = 200;
System.out.println(a == b);
System.out.println(c == d);
```
¿Qué imprime y por qué el resultado no es consistente entre ambas comparaciones?

<details>
<summary>Ver solución</summary>

```
true
false
```

`Integer` cachea automáticamente (autoboxing) los valores entre **-128 y 127** (`Integer cache`).
`127` reutiliza el mismo objeto cacheado, así que `==` (comparación de referencia) da `true`.
`200` está fuera del rango cacheado, por lo que `c` y `d` son objetos `Integer` distintos y
`==` da `false`. La lección: nunca comparar wrappers con `==`, usar `.equals()`.
</details>

---

## 2. Implementing Program Flow Control Using Decision and Looping Constructs

### 2.1 [Predicción] switch expression con pattern matching
```java
Object obj = 42;
String resultado = switch (obj) {
    case Integer i when i > 100 -> "grande";
    case Integer i -> "entero: " + i;
    case String s -> "texto: " + s;
    default -> "otro";
};
System.out.println(resultado);
```

<details>
<summary>Ver solución</summary>

Imprime `entero: 42`.

Es un *switch* con **pattern matching de tipos** y una **guarda `when`**. Java evalúa las ramas en
orden: `Integer i when i > 100` falla la guarda (42 no es > 100), pasa al siguiente `case Integer i`
que sí matchea y vincula `i = 42`.
</details>

---

### 2.2 [Depuración] switch expression exhaustivo
```java
enum Color { ROJO, VERDE, AZUL }

static String nombre(Color c) {
    String r = switch (c) {
        case ROJO -> "rojo";
        case VERDE -> "verde";
    };
    return r;
}
```
¿Compila? Corrige el problema.

<details>
<summary>Ver solución</summary>

**No compila.** Un `switch` usado como **expresión** debe ser exhaustivo: cubre todos los valores
del `enum` o incluye un `default`. Falta el caso `AZUL`.

```java
String r = switch (c) {
    case ROJO -> "rojo";
    case VERDE -> "verde";
    case AZUL -> "azul";
};
```
o alternativamente añadir `default ->`.
</details>

---

### 2.3 [Predicción] break/continue con etiquetas
```java
outer:
for (int i = 0; i < 3; i++) {
    for (int j = 0; j < 3; j++) {
        if (j == 1) continue outer;
        if (i == 2) break outer;
        System.out.println(i + "," + j);
    }
}
```

<details>
<summary>Ver solución</summary>

```
0,0
1,0
```

Cuando `j == 1`, `continue outer` salta directamente a la siguiente iteración del bucle **externo**
(sin llegar a evaluar `i == 2` con `j=1`). En la iteración `i=2, j=0` se imprimiría `2,0`, pero antes
se evalúa `if (i == 2) break outer;`, que corta todo antes de imprimir.
</details>

---

### 2.4 [Código] Patrones de records en switch
Dado:
```java
sealed interface Forma permits Circulo, Rectangulo {}
record Circulo(double radio) implements Forma {}
record Rectangulo(double base, double altura) implements Forma {}
```
Escribe un método `double area(Forma f)` usando **switch con pattern matching de records** (record
deconstruction) que calcule el área según el tipo, sin necesitar `default`.

<details>
<summary>Ver solución</summary>

```java
static double area(Forma f) {
    return switch (f) {
        case Circulo(double radio) -> Math.PI * radio * radio;
        case Rectangulo(double base, double altura) -> base * altura;
    };
}
```

Como `Forma` es `sealed` y solo permite `Circulo` y `Rectangulo`, el compilador puede verificar
exhaustividad sin `default`. Si más adelante se añade otro `permits`, el compilador exigirá
actualizar este `switch`, lo cual es una ventaja de los tipos sellados.
</details>

---

### 2.5 [Predicción] do-while y unnamed variables
```java
int total = 0;
int n = 5;
do {
    for (var _ : java.util.List.of(1, 2)) {
        total++;
    }
    n--;
} while (n > 0);
System.out.println(total);
```

<details>
<summary>Ver solución</summary>

Imprime `10`.

El **unnamed variable** `_` (finalizado en Java 22+) indica que no nos interesa el valor de cada
elemento de la lista, solo iterar sobre ella; el bucle `for` recorre 2 elementos por cada una de las
5 iteraciones del `do-while` (se ejecuta al menos una vez y continúa mientras `n > 0`), dando
`5 * 2 = 10`.
</details>

---

## 3. Applying Object-Oriented Principles in Java Programs

### 3.1 [Predicción] Constructores flexibles (flexible constructor bodies)
```java
class Persona {
    private final String nombre;
    Persona(String nombre) {
        if (nombre == null || nombre.isBlank()) {
            throw new IllegalArgumentException("nombre requerido");
        }
        this.nombre = nombre.trim();
        System.out.println("Persona creada: " + this.nombre);
    }
}
```
Este código ya usa **flexible constructor bodies** (JEP 482, Java 25). Explica qué reglas nuevas
permiten validar `nombre` *antes* de que `this.nombre` sea asignado, y qué sigue estando prohibido
antes de la asignación de campos `final`.

<details>
<summary>Ver solución</summary>

Antes de Java 22-25, cualquier sentencia antes de una llamada explícita a `this(...)`/`super(...)`
estaba prohibida. Con **flexible constructor bodies**, se permite ejecutar sentencias
*antes* de `super(...)` (o de la asignación de campos) siempre que esas sentencias:
- No lean el estado del objeto que aún no existe (no pueden llamar métodos de instancia ni acceder
  a `this` como objeto completo, aparte de asignar sus propios campos).
- No asignen campos heredados de la superclase antes de que `super()` se ejecute.

Lo que sigue prohibido: usar `this` como referencia de objeto completo (pasarlo a otro método,
leer un campo no inicializado) antes de que termine la cadena de constructores. En el ejemplo,
la validación con `throw` ocurre antes de la asignación de `this.nombre`, lo cual es válido porque
solo lanza una excepción y no depende de estado del objeto.
</details>

---

### 3.2 [Predicción] Overloading vs varargs
```java
static void mostrar(int a, int b) { System.out.println("dos ints"); }
static void mostrar(int... nums) { System.out.println("varargs"); }
static void mostrar(Integer a, Integer b) { System.out.println("dos Integer"); }

mostrar(1, 2);
```
¿Qué método se invoca y por qué, considerando las fases de resolución de sobrecarga de Java?

<details>
<summary>Ver solución</summary>

Se invoca `mostrar(int a, int b)` → imprime `dos ints`.

Java resuelve la sobrecarga en fases:
1. Sin autoboxing ni varargs → coincide `mostrar(int, int)` exactamente. Se detiene aquí.
2. (Solo si la fase 1 falla) con autoboxing.
3. (Solo si falla la 2) con varargs.

Como la fase 1 ya encuentra una coincidencia exacta, ni `Integer, Integer` (requiere autoboxing)
ni `int...` (requiere tratamiento varargs) se consideran.
</details>

---

### 3.3 [Predicción] Polimorfismo vs tipo de referencia
```java
class Animal { String sonido() { return "..."; } }
class Perro extends Animal {
    @Override String sonido() { return "Guau"; }
    String buscarPelota() { return "¡Trayendo!"; }
}

Animal a = new Perro();
System.out.println(a.sonido());
System.out.println(a instanceof Perro p ? p.buscarPelota() : "no aplica");
```

<details>
<summary>Ver solución</summary>

```
Guau
¡Trayendo!
```

`a.sonido()` se resuelve en **tiempo de ejecución** según el tipo del objeto real (`Perro`),
no según el tipo de la referencia (`Animal`) — esto es *dynamic dispatch*. `buscarPelota()` no
existe en `Animal`, así que solo es accesible tras un **pattern matching `instanceof`** que
además de comprobar el tipo, vincula la variable `p` como `Perro`.
</details>

---

### 3.4 [Código] Enum con campos, métodos y constructor
Crea un `enum Planeta` con campos `masa` (kg) y `radio` (m), un constructor, y un método de instancia
`gravedadSuperficial()` que calcule `G * masa / radio^2` (usa `G = 6.67300E-11`). Añade al menos
`MERCURIO` y `TIERRA`.

<details>
<summary>Ver solución</summary>

```java
enum Planeta {
    MERCURIO(3.303e+23, 2.4397e6),
    TIERRA(5.976e+24, 6.37814e6);

    private static final double G = 6.67300E-11;

    private final double masa;
    private final double radio;

    Planeta(double masa, double radio) {
        this.masa = masa;
        this.radio = radio;
    }

    double gravedadSuperficial() {
        return G * masa / (radio * radio);
    }
}
```

Los `enum` en Java son clases especiales: cada constante puede tener argumentos de constructor,
y el constructor de un `enum` es **implícitamente privado** (no puede ser `public`/`protected`).
</details>

---

### 3.5 [Predicción] Interfaces con métodos default, static y private
```java
interface Saludo {
    private String base() { return "Hola"; }
    default String saludar(String nombre) { return base() + ", " + nombre; }
    static Saludo formal() { return n -> "Estimado/a " + n; }
    String saludarPersonalizado(String nombre);
}
```
¿Es `Saludo` una interfaz funcional? Explica el rol de cada tipo de método (`private`, `default`,
`static`) y si `Saludo.formal()` podría implementarse con una lambda.

<details>
<summary>Ver solución</summary>

Sí, es una **interfaz funcional**: solo tiene **un** método abstracto (`saludarPersonalizado`);
`base()` (private), `saludar()` (default) y `formal()` (static) no cuentan porque tienen cuerpo.

- `private String base()`: lógica interna reutilizable por métodos `default` de la misma interfaz;
  no es visible fuera ni sobrescribible por implementaciones.
- `default String saludar(...)`: implementación de fábrica que las clases implementadoras heredan
  y pueden sobrescribir.
- `static Saludo formal()`: método de utilidad ligado a la interfaz, se invoca como `Saludo.formal()`,
  no se hereda a instancias.

`Saludo.formal()` sí puede devolver una lambda (`n -> "Estimado/a " + n`) porque implementa el único
método abstracto `saludarPersonalizado(String)`.
</details>

---

### 3.6 [Predicción] Records: igualdad, inmutabilidad y compact constructor
```java
record Punto(int x, int y) {
    Punto {
        if (x < 0 || y < 0) throw new IllegalArgumentException("coordenadas negativas");
    }
}

Punto p1 = new Punto(1, 2);
Punto p2 = new Punto(1, 2);
System.out.println(p1 == p2);
System.out.println(p1.equals(p2));
System.out.println(p1);
```

<details>
<summary>Ver solución</summary>

```
false
true
Punto[x=1, y=2]
```

`==` compara referencias: son dos objetos distintos → `false`. Los `record` generan automáticamente
`equals()`/`hashCode()` basados en **todos los componentes**, por lo que `p1.equals(p2)` es `true`.
`toString()` autogenerado sigue el formato `NombreRecord[campo1=valor1, campo2=valor2]`. El
**compact constructor** (`Punto { ... }`, sin lista de parámetros) permite validar/normalizar
antes de la asignación implícita final de los campos.
</details>

---

### 3.7 [Depuración] Sealed classes
```java
public sealed class Figura permits Circulo, Cuadrado {}
public final class Circulo extends Figura {}
public class Cuadrado extends Figura {}
```
¿Compila? Si no, ¿por qué?

<details>
<summary>Ver solución</summary>

**No compila.** Toda subclase directa permitida de una clase `sealed` debe declararse
`final`, `sealed` o `non-sealed`. `Cuadrado` no declara ninguno de estos modificadores.

Corrección:
```java
public final class Cuadrado extends Figura {}
```
o `public non-sealed class Cuadrado extends Figura {}` si se quiere permitir que otras clases
extiendan `Cuadrado` libremente.
</details>

---

### 3.8 [Predicción] Ciclo de vida de objetos y garbage collection
```java
class Recurso {
    @Override
    protected void finalize() {
        System.out.println("finalizando");
    }
}
Recurso r = new Recurso();
r = null;
System.gc();
```
¿Se garantiza que se imprima `"finalizando"`? Justifica y menciona la alternativa recomendada en
Java moderno.

<details>
<summary>Ver solución</summary>

**No hay garantía.** `System.gc()` es solo una **sugerencia** al recolector de basura, no una orden;
la JVM puede ignorarla o postergar la recolección, y `finalize()` está **deprecado desde Java 9**
y puede no ejecutarse nunca (o ejecutarse en un momento impredecible).

Alternativa recomendada: usar `try-with-resources` con `AutoCloseable`, o `java.lang.ref.Cleaner`
para liberar recursos de forma determinista/asociada al ciclo de vida, en vez de depender de GC.
</details>

---

## 4. Implementing Exception Handling in Java Applications

### 4.1 [Predicción] Orden de ejecución try/catch/finally
```java
static int metodo() {
    try {
        return 1;
    } finally {
        System.out.println("finally ejecutado");
    }
}
System.out.println(metodo());
```

<details>
<summary>Ver solución</summary>

```
finally ejecutado
1
```

`finally` **siempre** se ejecuta, incluso cuando el `try` contiene un `return`: el valor de retorno
(`1`) se calcula y se "guarda", se ejecuta `finally`, y solo después el método retorna efectivamente.
</details>

---

### 4.2 [Depuración] Multi-catch
```java
try {
    if (Math.random() > 0.5) throw new java.io.IOException("io");
    else throw new IllegalStateException("estado");
} catch (java.io.IOException | IllegalStateException e) {
    e = new RuntimeException("reemplazo");
    System.out.println(e.getMessage());
}
```
¿Compila? Justifica según las reglas de `multi-catch`.

<details>
<summary>Ver solución</summary>

**No compila.** En un bloque **multi-catch** (`catch (TipoA | TipoB e)`), la variable `e` es
**implícitamente final** (o efectivamente final); no se le puede reasignar dentro del `catch`.
Esto es distinto de un `catch` de un solo tipo, donde la variable sí puede reasignarse.

Corrección: usar otra variable, p. ej. `RuntimeException reemplazo = new RuntimeException(...)`.
</details>

---

### 4.3 [Código] Excepción personalizada
Define una excepción marcada (*checked*) `SaldoInsuficienteException` con un campo `double faltante`,
un constructor que reciba el mensaje y el monto faltante, y un getter. Escribe un método
`retirar(double saldo, double monto)` que la lance si `monto > saldo`.

<details>
<summary>Ver solución</summary>

```java
class SaldoInsuficienteException extends Exception {
    private final double faltante;

    public SaldoInsuficienteException(String mensaje, double faltante) {
        super(mensaje);
        this.faltante = faltante;
    }

    public double getFaltante() {
        return faltante;
    }
}

static double retirar(double saldo, double monto) throws SaldoInsuficienteException {
    if (monto > saldo) {
        throw new SaldoInsuficienteException("Saldo insuficiente", monto - saldo);
    }
    return saldo - monto;
}
```

Al extender `Exception` (no `RuntimeException`), es una **excepción verificada (checked)**: cualquier
método que la lance debe declararla con `throws` o manejarla con `try/catch`.
</details>

---

### 4.4 [Predicción] try-with-resources y orden de cierre
```java
class RecursoA implements AutoCloseable {
    public void close() { System.out.println("cerrando A"); }
}
class RecursoB implements AutoCloseable {
    public void close() { System.out.println("cerrando B"); }
}
try (RecursoA a = new RecursoA(); RecursoB b = new RecursoB()) {
    System.out.println("usando recursos");
}
```

<details>
<summary>Ver solución</summary>

```
usando recursos
cerrando B
cerrando A
```

Los recursos declarados en el `try-with-resources` se cierran automáticamente en **orden inverso**
al de su declaración (como una pila): el último recurso abierto (`b`) es el primero en cerrarse.
Esto importa cuando un recurso depende de otro (p. ej. un `Writer` envuelto sobre un
`OutputStream`): debe cerrarse antes el que "envuelve" al otro.
</details>

---

### 4.5 [Depuración] Excepción envuelta / suprimida
```java
class Recurso implements AutoCloseable {
    public void close() throws Exception { throw new Exception("error en close"); }
}
try (Recurso r = new Recurso()) {
    throw new RuntimeException("error en el cuerpo");
}
```
¿Cuál excepción "gana" (se propaga) y qué pasa con la otra?

<details>
<summary>Ver solución</summary>

La que se propaga es la `RuntimeException("error en el cuerpo")`, lanzada en el cuerpo del `try`.
La excepción lanzada por `close()` (`"error en close"`) **no se pierde**: se añade como
**excepción suprimida** (*suppressed exception*), accesible vía
`runtimeException.getSuppressed()`. Esto es un comportamiento propio de `try-with-resources`
que evita que errores de limpieza oculten el error original y viceversa.
</details>

---

## 5. Using Arrays and Collections to Store and Retrieve Data

### 5.1 [Predicción] Arrays multidimensionales y `Arrays.sort`
```java
int[][] matriz = {{3, 1}, {2, 0}};
Arrays.sort(matriz, Comparator.comparingInt(fila -> fila[0]));
for (int[] fila : matriz) System.out.println(Arrays.toString(fila));
```

<details>
<summary>Ver solución</summary>

```
[2, 0]
[3, 1]
```

`matriz` es un arreglo de arreglos (`int[][]`); se ordena comparando el **primer elemento** de
cada fila (`fila[0]`) mediante `Comparator.comparingInt`. `Arrays.toString` imprime arreglos
unidimensionales de forma legible (para arreglos multidimensionales haría falta
`Arrays.deepToString`).
</details>

---

### 5.2 [Predicción] Sequenced Collections (Java 21+)
```java
List<Integer> lista = new ArrayList<>(List.of(1, 2, 3));
lista.addFirst(0);
lista.addLast(4);
System.out.println(lista);
System.out.println(lista.getFirst() + " " + lista.getLast());
System.out.println(lista.reversed());
```

<details>
<summary>Ver solución</summary>

```
[0, 1, 2, 3, 4]
0 4
[4, 3, 2, 1, 0]
```

`List` (y `Deque`, `LinkedHashSet`, `LinkedHashMap`) implementan la interfaz **`SequencedCollection`**,
que aporta `addFirst`/`addLast`/`getFirst`/`getLast`/`reversed()` de forma uniforme sin depender
de casts a `LinkedList` ni de índices manuales. `reversed()` devuelve una **vista** en orden inverso,
no una copia mutable independiente.
</details>

---

### 5.3 [Código] Deque como pila y como cola
Usando `ArrayDeque`, escribe código que demuestre su uso como **pila** (LIFO, con `push`/`pop`) y
como **cola** (FIFO, con `offer`/`poll`), imprimiendo el resultado de cada operación.

<details>
<summary>Ver solución</summary>

```java
Deque<Integer> pila = new ArrayDeque<>();
pila.push(1);
pila.push(2);
pila.push(3);
System.out.println(pila.pop()); // 3 (LIFO)

Deque<Integer> cola = new ArrayDeque<>();
cola.offer(1);
cola.offer(2);
cola.offer(3);
System.out.println(cola.poll()); // 1 (FIFO)
```

`ArrayDeque` implementa tanto `Deque` (para uso como pila con `push`/`pop`/`peek` en la cabeza)
como una cola de doble extremo (`offer`/`poll` operan en la cola por defecto, en el orden FIFO).
Es más eficiente que `Stack` (legado, sincronizado) o `LinkedList` para estos casos.
</details>

---

### 5.4 [Predicción] Map: merge, computeIfAbsent
```java
Map<String, Integer> conteo = new HashMap<>();
for (String palabra : List.of("a", "b", "a", "c", "b", "a")) {
    conteo.merge(palabra, 1, Integer::sum);
}
System.out.println(new TreeMap<>(conteo));
```

<details>
<summary>Ver solución</summary>

Imprime `{a=3, b=2, c=1}`.

`merge(key, value, remappingFunction)`: si la clave no existe, inserta `value`; si existe, aplica
la función (`Integer::sum`) entre el valor actual y `value`. Es la forma idiomática de contar
ocurrencias sin `if (map.containsKey(...))`. Se envuelve en `TreeMap` solo para obtener una
salida con claves ordenadas y determinista para el ejemplo.
</details>

---

### 5.5 [Depuración] ConcurrentModificationException
```java
List<Integer> numeros = new ArrayList<>(List.of(1, 2, 3, 4, 5));
for (Integer n : numeros) {
    if (n % 2 == 0) numeros.remove(n);
}
```
¿Qué ocurre al ejecutar esto? ¿Cómo se corrige correctamente?

<details>
<summary>Ver solución</summary>

Lanza `ConcurrentModificationException`. El `for-each` usa un `Iterator` internamente, y modificar
la colección (`remove`) directamente mientras se itera invalida el iterador (falla-rápido / *fail-fast*).

Corrección con `Iterator` explícito:
```java
Iterator<Integer> it = numeros.iterator();
while (it.hasNext()) {
    if (it.next() % 2 == 0) it.remove();
}
```
o de forma más idiomática: `numeros.removeIf(n -> n % 2 == 0);`
</details>

---

### 5.6 [Código] Comparator encadenado
Dada una lista de records `record Empleado(String nombre, String departamento, double salario)`,
ordénala primero por `departamento` (ascendente) y luego por `salario` (descendente) usando
`Comparator` encadenado, sin bucles manuales.

<details>
<summary>Ver solución</summary>

```java
List<Empleado> empleados = ...; // datos
empleados.sort(
    Comparator.comparing(Empleado::departamento)
              .thenComparing(Comparator.comparingDouble(Empleado::salario).reversed())
);
```

`thenComparing` aplica un segundo criterio de desempate solo cuando el primero considera dos
elementos "iguales". `Comparator.comparingDouble(...).reversed()` invierte solo ese criterio parcial,
sin afectar el orden ascendente por `departamento`.
</details>

---

## 6. Processing Data Using Streams and Lambda Expressions

### 6.1 [Predicción] Streams perezosos (lazy)
```java
List<String> nombres = List.of("Ana", "Bob", "Carla");
Stream<String> stream = nombres.stream()
        .peek(n -> System.out.println("peek: " + n))
        .filter(n -> n.length() > 3);
System.out.println("stream creado, sin operación terminal aún");
long total = stream.count();
System.out.println("total=" + total);
```

<details>
<summary>Ver solución</summary>

```
stream creado, sin operación terminal aún
peek: Ana
peek: Bob
peek: Carla
total=2
```

Los streams son **perezosos**: las operaciones intermedias (`peek`, `filter`) no se ejecutan hasta
que se invoca una **operación terminal** (`count`). Por eso el mensaje "stream creado..." se imprime
antes que cualquier `peek`. (Nota: en implementaciones reales, `count()` a veces puede optimizarse
saltándose el recorrido si conoce el tamaño sin filtros, pero aquí hay `filter`, así que sí procesa
elemento por elemento).
</details>

---

### 6.2 [Código] Agrupación y partición
Dada `List<Integer> numeros = List.of(1,2,3,4,5,6,7,8,9,10)`:
1. Agrúpalos por si son pares o impares en un `Map<Boolean, List<Integer>>` usando `partitioningBy`.
2. Agrúpalos por su resto módulo 3 usando `groupingBy`, contando cuántos hay en cada grupo con
   `Collectors.counting()`.

<details>
<summary>Ver solución</summary>

```java
List<Integer> numeros = List.of(1,2,3,4,5,6,7,8,9,10);

Map<Boolean, List<Integer>> pares = numeros.stream()
        .collect(Collectors.partitioningBy(n -> n % 2 == 0));

Map<Integer, Long> porResto = numeros.stream()
        .collect(Collectors.groupingBy(n -> n % 3, Collectors.counting()));

System.out.println(pares);
System.out.println(porResto);
```

`partitioningBy` siempre produce exactamente 2 grupos (`true`/`false`), incluso si uno queda vacío.
`groupingBy` con un *downstream collector* (`counting()`) permite combinar la agrupación con una
reducción por grupo en una sola pasada.
</details>

---

### 6.3 [Predicción] flatMap
```java
List<List<Integer>> anidada = List.of(List.of(1, 2), List.of(3, 4), List.of());
List<Integer> plana = anidada.stream()
        .flatMap(List::stream)
        .toList();
System.out.println(plana);
```

<details>
<summary>Ver solución</summary>

Imprime `[1, 2, 3, 4]`.

`flatMap` transforma cada elemento (una `List<Integer>`) en su propio `Stream<Integer>` y luego
**aplana** todos esos streams en uno solo. Las listas vacías simplemente no aportan elementos.
`.toList()` (desde Java 16) es un atajo inmutable equivalente a
`.collect(Collectors.toUnmodifiableList())`.
</details>

---

### 6.4 [Código] Stream Gatherers (Java 22+, `Gatherer` API)
Usa `Stream.gather` con el gatherer incorporado `Gatherers.windowFixed(n)` para dividir
`List.of(1,2,3,4,5,6,7)` en ventanas fijas de tamaño 3, e imprime el resultado.

<details>
<summary>Ver solución</summary>

```java
List<List<Integer>> ventanas = Stream.of(1, 2, 3, 4, 5, 6, 7)
        .gather(Gatherers.windowFixed(3))
        .toList();
System.out.println(ventanas);
// [[1, 2, 3], [4, 5, 6], [7]]
```

Los **Gatherers** (JEP 485, finalizado en Java 24) generalizan las operaciones intermedias de streams
más allá de lo que permiten `map`/`filter`/`flatMap`, habilitando transformaciones con estado como
ventanas deslizantes/fijas, sin tener que caer a `Collectors` (que son solo para operaciones
terminales) ni escribir un `Spliterator` manual.
</details>

---

### 6.5 [Predicción] Reduce con identidad y combinador
```java
List<String> palabras = List.of("Java", "es", "genial");
int totalCaracteres = palabras.stream()
        .reduce(0, (acc, palabra) -> acc + palabra.length(), Integer::sum);
System.out.println(totalCaracteres);
```

<details>
<summary>Ver solución</summary>

Imprime `12` (4 + 2 + 6).

La sobrecarga de tres argumentos de `reduce` es `reduce(identidad, acumulador, combinador)`.
En un stream **secuencial** el `combinador` (`Integer::sum`) nunca llega a invocarse porque no hay
sub-resultados parciales que combinar: el `acumulador` ya procesa todo secuencialmente. El
`combinador` solo entra en juego en un **stream paralelo**, donde cada sub-tarea acumula su propio
resultado parcial (partiendo de la `identidad`) y luego esos parciales se combinan entre sí con
el `combinador`. Por eso la firma exige que `identidad` sea neutra para el `combinador` y que
`acumulador`/`combinador` sean compatibles: el resultado debe ser el mismo en secuencial o paralelo.
</details>

---

### 6.6 [Predicción] Streams paralelos y orden
```java
List<Integer> resultado = List.of(1, 2, 3, 4, 5).parallelStream()
        .map(n -> n * n)
        .toList();
System.out.println(resultado);
```
¿El orden del resultado está garantizado aunque el procesamiento sea paralelo? Explica por qué.

<details>
<summary>Ver solución</summary>

Sí, imprime `[1, 4, 9, 16, 25]` **en orden**, garantizado.

Aunque `parallelStream()` procesa los elementos en múltiples hilos sin orden determinado de
ejecución, las operaciones que **preservan el encuentro** (*encounter order*) como `map` y las
colecciones ordenadas de origen (`List`) hacen que la operación terminal (`toList()`) reensamble
el resultado respetando el orden original. Para streams paralelos, solo se pierde el orden si la
fuente no tiene orden definido (p. ej. un `HashSet`) o si se usan operaciones explícitamente
no ordenadas (`unordered()`), o al usar `forEach` (vs `forEachOrdered`).
</details>

---

## 7. Packaging and Deploying Java Code

### 7.1 [Predicción] module-info básico
```java
module com.example.app {
    requires java.sql;
    exports com.example.app.api;
}
```
Si una clase en `com.example.app.internal` (paquete **no exportado**) intenta ser usada por otro
módulo mediante `import com.example.app.internal.Helper;`, ¿qué ocurre al compilar?

<details>
<summary>Ver solución</summary>

**Error de compilación**: el paquete `com.example.app.internal` no es accesible desde fuera del
módulo porque no aparece en ninguna cláusula `exports`. Los módulos proporcionan **encapsulación
fuerte a nivel de paquete**: aunque la clase `Helper` sea `public`, si su paquete no se exporta,
otros módulos no pueden verla ni en tiempo de compilación ni de ejecución (salvo que se abra
específicamente con `opens` para reflexión, lo cual tampoco habilita acceso en compilación).
</details>

---

### 7.2 [Código] Service provider (uses/provides)
Define en `module-info.java` de un módulo `com.example.core` una interfaz de servicio
`com.example.core.Traductor`, y en otro módulo `com.example.impl` un proveedor
`com.example.impl.TraductorEspanol`. Escribe las declaraciones `module-info.java` necesarias en
ambos módulos y el código para consumir el servicio con `ServiceLoader`.

<details>
<summary>Ver solución</summary>

`com.example.core/module-info.java`:
```java
module com.example.core {
    exports com.example.core;
    uses com.example.core.Traductor;
}
```

`com.example.impl/module-info.java`:
```java
module com.example.impl {
    requires com.example.core;
    provides com.example.core.Traductor with com.example.impl.TraductorEspanol;
}
```

Consumo:
```java
ServiceLoader<Traductor> loader = ServiceLoader.load(Traductor.class);
for (Traductor t : loader) {
    System.out.println(t.traducir("hello"));
}
```

`uses` declara que el módulo **consume** el servicio (sin acoplarse a una implementación concreta);
`provides ... with ...` declara que un módulo **implementa** el servicio. `ServiceLoader` descubre
en tiempo de ejecución todas las implementaciones registradas por módulos en el *module path*.
</details>

---

### 7.3 [Depuración] Migración: automatic module vs unnamed module
Un JAR `libreria-legacy.jar` sin `module-info.class` se coloca en el **module path** (no en el
classpath). ¿Cómo se llama el módulo resultante y de dónde se deriva su nombre? ¿Qué diferencia
hay si en cambio se coloca en el **classpath**?

<details>
<summary>Ver solución</summary>

En el **module path**, un JAR sin `module-info.class` se convierte en un **automatic module**.
Su nombre se deriva:
1. Del atributo `Automatic-Module-Name` en `META-INF/MANIFEST.MF`, si el JAR lo declara.
2. Si no, del **nombre del archivo JAR** (quitando la versión y la extensión, y reemplazando
   caracteres no válidos como `-` por `.`), p. ej. `libreria-legacy-2.1.jar` → `libreria.legacy`.

Un automatic module **lee todos los demás módulos** (`requires` implícito de todo) y
**exporta todos sus paquetes**, actuando como puente de migración para código pre-módulos.

Si en cambio se coloca en el **classpath** clásico, todas sus clases pasan a formar parte del
**unnamed module** (módulo sin nombre): también puede leer todo y todos sus paquetes son
accesibles, pero otros módulos con nombre no pueden declarar `requires` sobre el unnamed module
(no tiene un nombre estable al que referirse), lo cual limita su uso como dependencia formal en
un grafo de módulos.
</details>

---

### 7.4 [Código] Compact source files / instance main methods (JEP 445/463, finalizado en Java 25 vía JEP 495)
Reescribe este programa clásico usando **compact source files** e **instance main methods**
(sin `public class`, sin `static`, sin `String[] args`, sin `public`):
```java
public class Hola {
    public static void main(String[] args) {
        System.out.println("Hola, mundo");
    }
}
```

<details>
<summary>Ver solución</summary>

```java
void main() {
    System.out.println("Hola, mundo");
}
```

Con esta característica (preview desde Java 21, finalizada en Java 25), el compilador genera
implícitamente una clase contenedora; `main` puede ser de **instancia** (no `static`), sin
modificador de acceso, y sin parámetro `String[] args` si no se necesita. También está disponible
`System.out` importado implícitamente vía `import module java.base;` (module import declarations,
otra característica del temario) para simplificar aún más ejemplos con `IO.println(...)`.
</details>

---

### 7.5 [Predicción] jlink y runtime images
¿Cuál es la diferencia principal entre empaquetar una aplicación como **JAR modular ejecutable**
(`java -jar app.jar`) y crear una **imagen de runtime personalizada** con `jlink`? Menciona al
menos una ventaja de `jlink`.

<details>
<summary>Ver solución</summary>

`java -jar app.jar` requiere que el usuario final tenga instalado un **JDK/JRE completo**
compatible; la aplicación depende de un runtime Java externo instalado por separado. `jlink`
(JEP 282) construye una **imagen de runtime a medida**
(`jlink --module-path ... --add-modules ... --output miapp/`) que incluye únicamente los módulos
de la plataforma que la aplicación realmente necesita (calculados por análisis del grafo de
módulos declarado en `module-info.java`), junto con un lanzador ejecutable propio.

Ventajas de `jlink`: imagen final más pequeña (no incluye módulos no usados como `java.desktop`
si la app no lo necesita), no requiere que el usuario final instale Java por separado (la imagen
es autocontenida y ejecutable directamente), y arranque potencialmente más rápido al reducir el
conjunto de módulos que la JVM debe considerar.
</details>

---

## 8. Implementing Multithreading for Concurrent Code Execution

### 8.1 [Predicción] Platform thread vs virtual thread
```java
Thread hiloPlataforma = new Thread(() -> System.out.println("plataforma: " + Thread.currentThread()));
Thread hiloVirtual = Thread.ofVirtual().unstarted(() -> System.out.println("virtual: " + Thread.currentThread()));
hiloPlataforma.start();
hiloVirtual.start();
```
¿Qué diferencia clave de recursos y escalabilidad hay entre ambos tipos de hilo?

<details>
<summary>Ver solución</summary>

Los **platform threads** son un envoltorio 1:1 sobre un hilo del sistema operativo: son costosos
de crear (stack de ~MB), y el número práctico que se puede tener vivo simultáneamente está
limitado (miles). Los **virtual threads** (finalizados en Java 21, JEP 444) son gestionados por
la JVM y se ejecutan sobre un pequeño pool de *carrier threads* (hilos de plataforma); son muy
ligeros (se pueden crear millones), y se "desmontan" del carrier thread automáticamente cuando
realizan una operación bloqueante (I/O, `Thread.sleep`, locks), liberando el carrier thread para
otras tareas. Están pensados para cargas con mucha concurrencia I/O-bound, no para paralelismo
CPU-bound intensivo.
</details>

---

### 8.2 [Código] ExecutorService con virtual threads y Callable
Escribe código que use `Executors.newVirtualThreadPerTaskExecutor()` dentro de un
`try-with-resources` para lanzar 3 tareas `Callable<Integer>` que devuelven `1`, `2` y `3`,
y sumar sus resultados usando los `Future` devueltos.

<details>
<summary>Ver solución</summary>

```java
try (ExecutorService executor = Executors.newVirtualThreadPerTaskExecutor()) {
    List<Callable<Integer>> tareas = List.of(() -> 1, () -> 2, () -> 3);
    List<Future<Integer>> futuros = executor.invokeAll(tareas);

    int total = 0;
    for (Future<Integer> f : futuros) {
        total += f.get();
    }
    System.out.println(total); // 6
}
```

`ExecutorService` implementa `AutoCloseable` desde Java 19, por lo que puede usarse en
`try-with-resources`: al cerrar, espera (`shutdown` + `awaitTermination` internamente) a que
terminen las tareas en curso. `invokeAll` bloquea hasta que todas las tareas terminen y devuelve
sus `Future` ya completados.
</details>

---

### 8.3 [Predicción] Scoped Values
```java
static final ScopedValue<String> USUARIO = ScopedValue.newInstance();

static void procesar() {
    System.out.println("Usuario actual: " + USUARIO.get());
}

ScopedValue.where(USUARIO, "ana").run(() -> procesar());
System.out.println(USUARIO.isBound());
```

<details>
<summary>Ver solución</summary>

Imprime:
```
Usuario actual: ana
false
```

`ScopedValue` (finalizado en Java 25, JEP 506) permite compartir un valor **inmutable** con el
código llamado dentro de un ámbito bien definido, sin pasar el valor como parámetro explícito por
toda la cadena de llamadas — una alternativa más segura y eficiente que `ThreadLocal`, pensada
para usarse con virtual threads. `ScopedValue.where(VALOR, dato).run(...)` vincula `VALOR` solo
**durante la ejecución de ese `run`**; dentro de `procesar()` (invocado dentro del `run`),
`USUARIO.get()` devuelve `"ana"`. Una vez que `run(...)` termina, la vinculación se deshace
automáticamente: fuera de ese ámbito, `USUARIO.isBound()` es `false` y llamar a `USUARIO.get()`
lanzaría `NoSuchElementException`. A diferencia de `ThreadLocal`, no hay forma de mutar el valor
una vez vinculado ni de que quede "filtrado" tras el `run` (evita fugas de memoria y estado
inconsistente entre tareas en un pool de hilos).
</details>

---

### 8.4 [Depuración] Condición de carrera sin sincronización
```java
class Contador {
    private int valor = 0;
    void incrementar() { valor++; }
    int getValor() { return valor; }
}

Contador contador = new Contador();
try (var executor = Executors.newFixedThreadPool(4)) {
    for (int i = 0; i < 1000; i++) {
        executor.submit(contador::incrementar);
    }
}
System.out.println(contador.getValor());
```
¿Se garantiza que imprima `1000`? Explica por qué y da dos formas distintas de arreglarlo.

<details>
<summary>Ver solución</summary>

**No**, no está garantizado; lo más probable es que imprima un valor **menor a 1000** (o, con
menor probabilidad, el correcto, de forma no determinista). `valor++` no es atómico: es en
realidad *leer-incrementar-escribir* en tres pasos. Con 4 hilos ejecutando `incrementar()`
concurrentemente sobre el mismo objeto `contador`, dos hilos pueden leer el mismo valor antes de
que ninguno escriba el resultado incrementado, perdiendo un incremento (*race condition*).

Dos formas de arreglarlo:

1. **Sincronización explícita** con `synchronized`:
   ```java
   synchronized void incrementar() { valor++; }
   ```
2. **API concurrente sin bloqueo** con `java.util.concurrent.atomic.AtomicInteger`:
   ```java
   class Contador {
       private final AtomicInteger valor = new AtomicInteger();
       void incrementar() { valor.incrementAndGet(); }
       int getValor() { return valor.get(); }
   }
   ```
   `AtomicInteger` usa operaciones **compare-and-swap** (CAS) a nivel de hardware, evitando el
   bloqueo de `synchronized` y ofreciendo mejor rendimiento bajo alta contención.
</details>

---

### 8.5 [Código] Procesamiento concurrente de colecciones
Usa un `ConcurrentHashMap` para contar en paralelo la frecuencia de longitudes de palabras de una
lista grande de `String`, usando `parallelStream()` y `merge`.

<details>
<summary>Ver solución</summary>

```java
List<String> palabras = List.of("java", "es", "muy", "potente", "y", "moderno");
ConcurrentHashMap<Integer, Integer> frecuencias = new ConcurrentHashMap<>();

palabras.parallelStream().forEach(p ->
        frecuencias.merge(p.length(), 1, Integer::sum));

System.out.println(frecuencias);
```

`ConcurrentHashMap` permite escrituras concurrentes seguras sin bloquear todo el mapa (usa
segmentación/CAS internamente), a diferencia de `HashMap` (no thread-safe) o
`Collections.synchronizedMap` (bloquea todo el mapa en cada operación). `merge` es atómico por
clave en `ConcurrentHashMap`.
</details>

---

## 9. Performing Input and Output Operations Using the Java I/O API

### 9.1 [Código] Lectura de consola con try-with-resources
Escribe un programa que lea líneas de `System.in` con `BufferedReader` hasta que el usuario
escriba `"salir"`, imprimiendo cada línea en mayúsculas.

<details>
<summary>Ver solución</summary>

```java
try (BufferedReader reader = new BufferedReader(new InputStreamReader(System.in))) {
    String linea;
    while ((linea = reader.readLine()) != null && !linea.equals("salir")) {
        System.out.println(linea.toUpperCase());
    }
} catch (IOException e) {
    e.printStackTrace();
}
```

`readLine()` devuelve `null` al llegar a fin de flujo (EOF), por eso se comprueba junto con la
condición de salida `"salir"`. Envolver `System.in` en `BufferedReader`/`InputStreamReader` permite
leer texto línea a línea de forma eficiente (con buffer) en vez de byte a byte.
</details>

---

### 9.2 [Predicción] Serialización con `transient`
```java
class Sesion implements Serializable {
    String usuario;
    transient String token;
    Sesion(String usuario, String token) {
        this.usuario = usuario;
        this.token = token;
    }
}
```
Tras serializar una instancia de `Sesion` a un archivo y deserializarla, ¿qué valor tendrá el
campo `token`? ¿Por qué?

<details>
<summary>Ver solución</summary>

`token` será `null` tras deserializar.

El modificador **`transient`** marca un campo para que sea **excluido explícitamente** del proceso
de serialización estándar. Al deserializar, ese campo recibe el valor por defecto de su tipo
(`null` para tipos referencia, `0`/`false` para primitivos). Se usa típicamente para datos
sensibles (contraseñas, tokens) o que no tiene sentido persistir (cachés, hilos, streams).
</details>

---

### 9.3 [Código] java.nio.file: recorrer y filtrar un directorio
Usando `java.nio.file.Files` y `Path`, escribe código que recorra recursivamente un directorio y
liste solo los archivos con extensión `.java`, imprimiendo su tamaño en bytes.

<details>
<summary>Ver solución</summary>

```java
Path raiz = Path.of("src");
try (Stream<Path> paths = Files.walk(raiz)) {
    paths.filter(Files::isRegularFile)
         .filter(p -> p.toString().endsWith(".java"))
         .forEach(p -> {
             try {
                 System.out.println(p + " -> " + Files.size(p) + " bytes");
             } catch (IOException e) {
                 throw new UncheckedIOException(e);
             }
         });
}
```

`Files.walk` devuelve un `Stream<Path>` **perezoso** que recorre el árbol de directorios; como
implementa recursos subyacentes (file handles), debe cerrarse, de ahí el `try-with-resources`.
`Files.size` puede lanzar `IOException` (checked), por lo que dentro de una lambda debe
capturarse y relanzarse como `UncheckedIOException` si no se quiere un `try/catch` verboso.
</details>

---

### 9.4 [Predicción] Path: resolve, normalize, relativize
```java
Path base = Path.of("/home/usuario/proyecto");
Path relativo = base.resolve("../otro/archivo.txt");
System.out.println(relativo);
System.out.println(relativo.normalize());
```

<details>
<summary>Ver solución</summary>

```
/home/usuario/proyecto/../otro/archivo.txt
/home/usuario/otro/archivo.txt
```

`resolve` concatena rutas (si el argumento es relativo, lo añade al final de `base`) sin validar ni
simplificar `.`/`..`. `normalize()` simplifica la ruta eliminando elementos redundantes
(`..` sube un nivel, `.` se elimina) **sin tocar el sistema de archivos** (no verifica que la ruta
exista realmente).
</details>

---

## 10. Developing Applications with Localization Support

### 10.1 [Predicción] Locale y formato de números
```java
double monto = 1234567.891;
NumberFormat nfChile = NumberFormat.getCurrencyInstance(Locale.of("es", "CL"));
NumberFormat nfUS = NumberFormat.getCurrencyInstance(Locale.US);
System.out.println(nfChile.format(monto));
System.out.println(nfUS.format(monto));
```
¿Por qué el resultado difiere no solo en el símbolo de moneda sino también en la cantidad de
decimales mostrados?

<details>
<summary>Ver solución</summary>

`NumberFormat.getCurrencyInstance(Locale)` usa las convenciones de formato **de la moneda asociada
al locale**, no solo separadores de miles/decimales distintos. El peso chileno (`CLP`) es una
moneda sin subunidades prácticas de uso común, por lo que su formato típico **no muestra
decimales**, mientras que el dólar estadounidense (`USD`) muestra 2 decimales. `Locale.of(...)`
(API moderna desde Java 19, reemplaza al constructor `new Locale(...)` deprecado) construye el
locale a partir de código de idioma y país.
</details>

---

### 10.2 [Código] ResourceBundle
Crea (conceptualmente) dos archivos de propiedades `mensajes_es.properties` y
`mensajes_en.properties` con una clave `saludo`, y escribe el código Java que cargue el
`ResourceBundle` adecuado según un `Locale` recibido como parámetro e imprima el mensaje.

<details>
<summary>Ver solución</summary>

`mensajes_es.properties`:
```properties
saludo=Hola, {0}!
```

`mensajes_en.properties`:
```properties
saludo=Hello, {0}!
```

Código:
```java
static void saludar(Locale locale, String nombre) {
    ResourceBundle bundle = ResourceBundle.getBundle("mensajes", locale);
    String plantilla = bundle.getString("saludo");
    System.out.println(MessageFormat.format(plantilla, nombre));
}

saludar(Locale.of("es"), "Ana");  // Hola, Ana!
saludar(Locale.of("en"), "Ana");  // Hello, Ana!
```

`ResourceBundle.getBundle` busca el archivo cuyo sufijo coincide con el `Locale` (con
mecanismo de *fallback*: si no existe `mensajes_es_CL.properties`, prueba `mensajes_es.properties`,
y finalmente el bundle por defecto sin sufijo). `MessageFormat` interpola los `{0}` con los
argumentos posicionales.
</details>

---

### 10.3 [Predicción] Formato de fechas localizado
```java
LocalDate fecha = LocalDate.of(2026, 7, 5);
DateTimeFormatter formatoEs = DateTimeFormatter.ofLocalizedDate(FormatStyle.LONG).withLocale(Locale.of("es", "ES"));
DateTimeFormatter formatoUs = DateTimeFormatter.ofLocalizedDate(FormatStyle.LONG).withLocale(Locale.US);
System.out.println(fecha.format(formatoEs));
System.out.println(fecha.format(formatoUs));
```
¿Qué diferencia de orden/idioma esperas entre ambas salidas y qué método permite cambiar el
`Locale` de un formateador ya creado sin reconstruirlo desde cero?

<details>
<summary>Ver solución</summary>

Aproximadamente:
```
5 de julio de 2026
July 5, 2026
```

(El formato exacto depende de los datos CLDR de la JVM, pero el idioma y el orden día/mes/año
cambian según el locale). El método clave es **`withLocale(Locale)`**, que devuelve un **nuevo**
`DateTimeFormatter` inmutable con el mismo patrón/estilo pero un locale distinto — los
`DateTimeFormatter` son inmutables y *thread-safe*, por lo que "cambiar" el locale siempre implica
crear una nueva instancia derivada, nunca mutar la original.
</details>

---

### 10.4 [Código] Formato de porcentaje
Escribe código que, dado un valor `double razon = 0.4567`, lo imprima como porcentaje con 1 decimal
usando `NumberFormat.getPercentInstance`, tanto en `Locale.US` como en un locale que use coma
decimal (por ejemplo `Locale.of("es", "CL")` o `Locale.GERMANY`).

<details>
<summary>Ver solución</summary>

```java
double razon = 0.4567;

NumberFormat pctUs = NumberFormat.getPercentInstance(Locale.US);
pctUs.setMaximumFractionDigits(1);
System.out.println(pctUs.format(razon)); // 45.7%

NumberFormat pctDe = NumberFormat.getPercentInstance(Locale.GERMANY);
pctDe.setMaximumFractionDigits(1);
System.out.println(pctDe.format(razon)); // 45,7%
```

`getPercentInstance` multiplica automáticamente el valor por 100 y añade el símbolo `%`
correspondiente al locale. `setMaximumFractionDigits` controla la precisión igual que en
`NumberFormat` genérico; el separador decimal (`.` vs `,`) lo determina el `Locale`, no hay que
reemplazarlo manualmente con `String.replace`.
</details>

---

## Cómo usar esta guía

1. Intenta resolver cada ejercicio **sin mirar la solución**, idealmente compilando y ejecutando
   el código real (`java NombreArchivo.java` o compact source files desde Java 25).
2. Para los ejercicios de **[Predicción]**, escribe tu respuesta antes de expandir el `<details>`.
3. Repite los ejercicios de **[Depuración]** modificando el código hasta que compile/funcione
   correctamente, no solo leas la explicación.
4. Revisa [00-Indice.md](00-Indice.md) y los capítulos 01–10 para profundizar en la teoría de
   cada sección antes de repetir los ejercicios que falles.
