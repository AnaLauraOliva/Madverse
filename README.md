# Madverse

Madverse es un motor genérico que permite modelar distintos universos de personajes organizados en grupos, guardarlos en archivos y hacerles consultas. Los universos son datos que se cargan desde archivos, y el usuario puede definir uno nuevo sin programar desde un menú en consola.

## Qué permite hacer

- Definir el esquema de un universo: propiedades de los personajes, roles, grupos y tipos de relaciones.
- Registrar personajes con su grupo, roles, valores de propiedades y relaciones.
- Guardar, cargar y cambiar entre varios universos.
- Hacer consultas que funcionan igual en cualquier universo.

## Qué contendrá

|Archivo|Funcionalidad prevista|
|-------|----------------------|
|main.pl|Punto de entrada: cargará los demás archivos|
|motor.pl|Funcionamiento central del motor de modelado|
|queries.pl|Contendrá las reglas de las consultas (solo los cálculos)|
|persistence.pl|Se encarga de toda la lógica de la persistencia|
|menu.pl|Contendrá el menú interactivo en consola|
|universes|Aquí se guardarán los datos de los universos|

## Ejecución

 ```bash
 swipl main.pl
 ```

Cuando aparezca el aviso `?-`:

```prolog
?- start.
```

Para salir del menú 0, para salir de Prolog, `halt.`

## Versión web (GUI)

La GUI web vive en `frontend/gui` (React + Vite + TailwindCSS + TypeScript) y habla con el motor a través de una API HTTP en Prolog.

### Abrir la app

Desde la raíz del proyecto:

```bash
swipl web.pl
```

Luego abre <http://localhost:8080> en el navegador. Ese único comando arranca la API y sirve la GUI compilada.

Para detener el servidor:

```bash
# si lo arrancaste en esta terminal
Ctrl+C

# si quedó corriendo en segundo plano
pkill -f "swipl web.pl"
```

> Si la carpeta `frontend/gui/dist` no existe todavía, compílala una vez:
>
> ```bash
> cd frontend/gui
> npm install
> npm run build
> cd ../..
> ```
>
> Después vuelve a ejecutar `swipl web.pl`.

El puerto se puede cambiar con la variable `MADVERSE_PORT`:

```bash
MADVERSE_PORT=9000 swipl web.pl   # http://localhost:9000
```

### Modo desarrollo (recarga en caliente)

Con el servidor Prolog ya corriendo, en otra terminal:

```bash
cd frontend/gui
npm install
npm run dev
```

Abre <http://localhost:5173>. Vite redirige `/api` al motor en el puerto 8080, así que los cambios en el código se ven al instante sin recompilar.

Los universos se guardan en `backend/universes/`.
