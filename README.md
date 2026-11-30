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
