universe(nanatsu_no_taizai).
def_property(nanatsu_no_taizai, raza, text).
def_property(nanatsu_no_taizai, edad, number).
def_property(nanatsu_no_taizai, estado, text).
def_property(nanatsu_no_taizai, afiliación, text).
def_property(nanatsu_no_taizai, rango, text).
def_property(nanatsu_no_taizai, habilidad, text).
def_property(nanatsu_no_taizai, pecado, text).
def_property(nanatsu_no_taizai, símbolo, text).
def_property(nanatsu_no_taizai, tesoro_sagrado, text).
def_property(nanatsu_no_taizai, nivel_de_poder, number).
def_property(nanatsu_no_taizai, mandamiento, text).
def_role(nanatsu_no_taizai, capitán).
def_role(nanatsu_no_taizai, cantinero).
def_role(nanatsu_no_taizai, caballero_sagrado).
def_role(nanatsu_no_taizai, mago).
def_role(nanatsu_no_taizai, rey_hada).
def_role(nanatsu_no_taizai, rey).
def_role(nanatsu_no_taizai, príncipe).
def_role(nanatsu_no_taizai, reina).
def_role(nanatsu_no_taizai, limpiador).
def_group(nanatsu_no_taizai, siete_pecados_capitales).
def_group(nanatsu_no_taizai, caballeros_sagrados_de_liones).
def_group(nanatsu_no_taizai, stigma).
def_group(nanatsu_no_taizai, cuatro_arcángeles).
def_group(nanatsu_no_taizai, diez_mandamientos).
def_relationship(nanatsu_no_taizai, enemigo).
def_relationship(nanatsu_no_taizai, amigo).
def_relationship(nanatsu_no_taizai, hermano).
def_relationship(nanatsu_no_taizai, cónyuge).
def_relationship(nanatsu_no_taizai, padre).
def_relationship(nanatsu_no_taizai, interés_amoroso).
character(nanatsu_no_taizai, escanor).
character(nanatsu_no_taizai, merlín).
character(nanatsu_no_taizai, meliodas).
character(nanatsu_no_taizai, ban).
character(nanatsu_no_taizai, harlequín).
character(nanatsu_no_taizai, diane).
character(nanatsu_no_taizai, gowther).
character(nanatsu_no_taizai, elizabeth).
character(nanatsu_no_taizai, zeldris).
character(nanatsu_no_taizai, mael).
character(nanatsu_no_taizai, gilthunder).
character(nanatsu_no_taizai, griamore).
character(nanatsu_no_taizai, hawk).
character(nanatsu_no_taizai, bartra_liones).
character(nanatsu_no_taizai, howzer).
belongs_to(nanatsu_no_taizai, escanor, siete_pecados_capitales).
belongs_to(nanatsu_no_taizai, escanor, caballeros_sagrados_de_liones).
belongs_to(nanatsu_no_taizai, merlín, siete_pecados_capitales).
belongs_to(nanatsu_no_taizai, merlín, caballeros_sagrados_de_liones).
belongs_to(nanatsu_no_taizai, meliodas, siete_pecados_capitales).
belongs_to(nanatsu_no_taizai, meliodas, caballeros_sagrados_de_liones).
belongs_to(nanatsu_no_taizai, meliodas, diez_mandamientos).
belongs_to(nanatsu_no_taizai, meliodas, stigma).
belongs_to(nanatsu_no_taizai, ban, siete_pecados_capitales).
belongs_to(nanatsu_no_taizai, ban, caballeros_sagrados_de_liones).
belongs_to(nanatsu_no_taizai, harlequín, siete_pecados_capitales).
belongs_to(nanatsu_no_taizai, harlequín, caballeros_sagrados_de_liones).
belongs_to(nanatsu_no_taizai, diane, siete_pecados_capitales).
belongs_to(nanatsu_no_taizai, diane, caballeros_sagrados_de_liones).
belongs_to(nanatsu_no_taizai, gowther, siete_pecados_capitales).
belongs_to(nanatsu_no_taizai, gowther, caballeros_sagrados_de_liones).
belongs_to(nanatsu_no_taizai, gowther, diez_mandamientos).
belongs_to(nanatsu_no_taizai, elizabeth, stigma).
belongs_to(nanatsu_no_taizai, zeldris, diez_mandamientos).
belongs_to(nanatsu_no_taizai, mael, cuatro_arcángeles).
belongs_to(nanatsu_no_taizai, mael, stigma).
belongs_to(nanatsu_no_taizai, mael, diez_mandamientos).
belongs_to(nanatsu_no_taizai, gilthunder, caballeros_sagrados_de_liones).
belongs_to(nanatsu_no_taizai, gilthunder, stigma).
belongs_to(nanatsu_no_taizai, griamore, caballeros_sagrados_de_liones).
belongs_to(nanatsu_no_taizai, griamore, stigma).
belongs_to(nanatsu_no_taizai, hawk, stigma).
belongs_to(nanatsu_no_taizai, howzer, caballeros_sagrados_de_liones).
has_role(nanatsu_no_taizai, escanor, caballero_sagrado).
has_role(nanatsu_no_taizai, escanor, cantinero).
has_role(nanatsu_no_taizai, merlín, mago).
has_role(nanatsu_no_taizai, merlín, caballero_sagrado).
has_role(nanatsu_no_taizai, meliodas, capitán).
has_role(nanatsu_no_taizai, meliodas, caballero_sagrado).
has_role(nanatsu_no_taizai, meliodas, rey).
has_role(nanatsu_no_taizai, ban, caballero_sagrado).
has_role(nanatsu_no_taizai, ban, rey).
has_role(nanatsu_no_taizai, harlequín, rey_hada).
has_role(nanatsu_no_taizai, harlequín, caballero_sagrado).
has_role(nanatsu_no_taizai, gowther, caballero_sagrado).
has_role(nanatsu_no_taizai, diane, caballero_sagrado).
has_role(nanatsu_no_taizai, escanor, príncipe).
has_role(nanatsu_no_taizai, elizabeth, reina).
has_role(nanatsu_no_taizai, zeldris, capitán).
has_role(nanatsu_no_taizai, zeldris, rey).
has_role(nanatsu_no_taizai, hawk, limpiador).
has_role(nanatsu_no_taizai, bartra_liones, rey).
has_role(nanatsu_no_taizai, howzer, caballero_sagrado).
property(nanatsu_no_taizai, escanor, raza, humano).
property(nanatsu_no_taizai, escanor, edad, 40).
property(nanatsu_no_taizai, escanor, estado, fallecido).
property(nanatsu_no_taizai, escanor, afiliación, reino_de_castelio).
property(nanatsu_no_taizai, escanor, afiliación, reino_de_liones).
property(nanatsu_no_taizai, escanor, rango, diamante).
property(nanatsu_no_taizai, escanor, habilidad, sunshine).
property(nanatsu_no_taizai, escanor, pecado, orgullo).
property(nanatsu_no_taizai, escanor, símbolo, león).
property(nanatsu_no_taizai, escanor, tesoro_sagrado, hacha_divina_rhitta).
property(nanatsu_no_taizai, escanor, nivel_de_poder, 114000).
property(nanatsu_no_taizai, merlín, raza, humano).
property(nanatsu_no_taizai, merlín, edad, 3000).
property(nanatsu_no_taizai, merlín, estado, vivo).
property(nanatsu_no_taizai, merlín, afiliación, belialuin).
property(nanatsu_no_taizai, merlín, afiliación, reino_de_liones).
property(nanatsu_no_taizai, merlín, afiliación, reino_de_camelot).
property(nanatsu_no_taizai, merlín, rango, diamante).
property(nanatsu_no_taizai, merlín, habilidad, infinito).
property(nanatsu_no_taizai, merlín, pecado, gula).
property(nanatsu_no_taizai, merlín, símbolo, jabalí).
property(nanatsu_no_taizai, merlín, tesoro_sagrado, esfera_de_hechizos_aldan).
property(nanatsu_no_taizai, merlín, nivel_de_poder, 220000).
property(nanatsu_no_taizai, meliodas, raza, demonio).
property(nanatsu_no_taizai, meliodas, estado, vivo).
property(nanatsu_no_taizai, meliodas, afiliación, reino_de_liones).
property(nanatsu_no_taizai, meliodas, afiliación, reino_de_danafor).
property(nanatsu_no_taizai, meliodas, rango, diamante).
property(nanatsu_no_taizai, meliodas, habilidad, oscuridad).
property(nanatsu_no_taizai, meliodas, pecado, ira).
property(nanatsu_no_taizai, meliodas, símbolo, dragón).
property(nanatsu_no_taizai, meliodas, tesoro_sagrado, lostvayne).
property(nanatsu_no_taizai, meliodas, nivel_de_poder, 1962000).
property(nanatsu_no_taizai, ban, raza, humano).
property(nanatsu_no_taizai, ban, edad, 53).
property(nanatsu_no_taizai, ban, estado, vivo).
property(nanatsu_no_taizai, ban, afiliación, bosque_del_rey_hada).
property(nanatsu_no_taizai, ban, afiliación, reino_de_liones).
property(nanatsu_no_taizai, ban, afiliación, reino_de_benwick).
property(nanatsu_no_taizai, ban, rango, diamante).
property(nanatsu_no_taizai, ban, habilidad, snatch).
property(nanatsu_no_taizai, ban, pecado, avaricia).
property(nanatsu_no_taizai, ban, símbolo, zorro).
property(nanatsu_no_taizai, ban, tesoro_sagrado, courechouse).
property(nanatsu_no_taizai, ban, nivel_de_poder, 437000).
property(nanatsu_no_taizai, harlequín, raza, hada).
property(nanatsu_no_taizai, harlequín, edad, 1300).
property(nanatsu_no_taizai, harlequín, estado, vivo).
property(nanatsu_no_taizai, harlequín, afiliación, bosque_del_rey_hada).
property(nanatsu_no_taizai, harlequín, afiliación, reino_de_liones).
property(nanatsu_no_taizai, harlequín, rango, diamante).
property(nanatsu_no_taizai, harlequín, habilidad, desastre).
property(nanatsu_no_taizai, harlequín, pecado, pereza).
property(nanatsu_no_taizai, harlequín, símbolo, grizzly).
property(nanatsu_no_taizai, harlequín, tesoro_sagrado, lanza_sagrada_chastiefol).
property(nanatsu_no_taizai, harlequín, nivel_de_poder, 416000).
property(nanatsu_no_taizai, diane, raza, gigante).
property(nanatsu_no_taizai, diane, edad, 750).
property(nanatsu_no_taizai, diane, estado, vivo).
property(nanatsu_no_taizai, diane, afiliación, megadozer).
property(nanatsu_no_taizai, diane, afiliación, reino_de_liones).
property(nanatsu_no_taizai, diane, rango, diamante).
property(nanatsu_no_taizai, diane, habilidad, creation).
property(nanatsu_no_taizai, diane, pecado, envidia).
property(nanatsu_no_taizai, diane, símbolo, serpiente).
property(nanatsu_no_taizai, diane, tesoro_sagrado, martillo_de_guerra_gideon).
property(nanatsu_no_taizai, diane, nivel_de_poder, 88000).
property(nanatsu_no_taizai, gowther, raza, muñeco).
property(nanatsu_no_taizai, gowther, edad, 4780).
property(nanatsu_no_taizai, gowther, estado, vivo).
property(nanatsu_no_taizai, gowther, afiliación, reino_de_liones).
property(nanatsu_no_taizai, gowther, rango, diamante).
property(nanatsu_no_taizai, gowther, habilidad, invasion).
property(nanatsu_no_taizai, gowther, pecado, lujuria).
property(nanatsu_no_taizai, gowther, símbolo, cabra).
property(nanatsu_no_taizai, gowther, tesoro_sagrado, doble_arco_herrit).
property(nanatsu_no_taizai, gowther, nivel_de_poder, 35400).
property(nanatsu_no_taizai, elizabeth, raza, diosa).
property(nanatsu_no_taizai, elizabeth, edad, 32).
property(nanatsu_no_taizai, elizabeth, estado, vivo).
property(nanatsu_no_taizai, elizabeth, afiliación, reino_de_liones).
property(nanatsu_no_taizai, elizabeth, habilidad, ark).
property(nanatsu_no_taizai, elizabeth, nivel_de_poder, 1925).
property(nanatsu_no_taizai, zeldris, raza, demonio).
property(nanatsu_no_taizai, zeldris, edad, 3253).
property(nanatsu_no_taizai, meliodas, edad, 3254).
property(nanatsu_no_taizai, zeldris, estado, vivo).
property(nanatsu_no_taizai, zeldris, habilidad, oscuridad).
property(nanatsu_no_taizai, zeldris, mandamiento, piedad).
property(nanatsu_no_taizai, zeldris, nivel_de_poder, 61000).
property(nanatsu_no_taizai, mael, raza, diosa).
property(nanatsu_no_taizai, mael, edad, 3380).
property(nanatsu_no_taizai, mael, estado, vivo).
property(nanatsu_no_taizai, mael, afiliación, clan_de_las_diosas).
property(nanatsu_no_taizai, mael, rango, arcángel).
property(nanatsu_no_taizai, mael, habilidad, taiyo).
property(nanatsu_no_taizai, mael, nivel_de_poder, 60000).
property(nanatsu_no_taizai, mael, mandamiento, amor).
property(nanatsu_no_taizai, gilthunder, raza, humano).
property(nanatsu_no_taizai, gilthunder, edad, 21).
property(nanatsu_no_taizai, gilthunder, estado, vivo).
property(nanatsu_no_taizai, gilthunder, afiliación, reino_de_liones).
property(nanatsu_no_taizai, gilthunder, rango, diamante).
property(nanatsu_no_taizai, gilthunder, habilidad, thunderbolt).
property(nanatsu_no_taizai, gilthunder, nivel_de_poder, 2330).
property(nanatsu_no_taizai, griamore, raza, humano).
property(nanatsu_no_taizai, griamore, estado, vivo).
property(nanatsu_no_taizai, griamore, afiliación, reino_de_liones).
property(nanatsu_no_taizai, griamore, rango, zafiro).
property(nanatsu_no_taizai, griamore, habilidad, wall).
property(nanatsu_no_taizai, griamore, nivel_de_poder, 1520).
property(nanatsu_no_taizai, hawk, raza, cerdo).
property(nanatsu_no_taizai, hawk, estado, vivo).
property(nanatsu_no_taizai, hawk, afiliación, stigma).
property(nanatsu_no_taizai, hawk, afiliación, boar_hat).
property(nanatsu_no_taizai, hawk, habilidad, transpork).
property(nanatsu_no_taizai, hawk, nivel_de_poder, 30).
property(nanatsu_no_taizai, bartra_liones, raza, humano).
property(nanatsu_no_taizai, bartra_liones, habilidad, vision).
property(nanatsu_no_taizai, howzer, raza, humano).
property(nanatsu_no_taizai, howzer, edad, 21).
property(nanatsu_no_taizai, howzer, estado, vivo).
property(nanatsu_no_taizai, howzer, afiliación, reino_de_liones).
property(nanatsu_no_taizai, howzer, rango, diamante).
property(nanatsu_no_taizai, howzer, habilidad, tempest).
property(nanatsu_no_taizai, howzer, nivel_de_poder, 2350).
relationship(nanatsu_no_taizai, interés_amoroso, escanor, merlín).
relationship(nanatsu_no_taizai, amigo, escanor, meliodas).
relationship(nanatsu_no_taizai, amigo, escanor, ban).
relationship(nanatsu_no_taizai, amigo, escanor, harlequín).
relationship(nanatsu_no_taizai, amigo, escanor, diane).
relationship(nanatsu_no_taizai, amigo, escanor, gowther).
relationship(nanatsu_no_taizai, amigo, escanor, elizabeth).
relationship(nanatsu_no_taizai, amigo, escanor, hawk).
relationship(nanatsu_no_taizai, amigo, merlín, escanor).
relationship(nanatsu_no_taizai, amigo, merlín, meliodas).
relationship(nanatsu_no_taizai, amigo, merlín, ban).
relationship(nanatsu_no_taizai, amigo, merlín, harlequín).
relationship(nanatsu_no_taizai, amigo, merlín, diane).
relationship(nanatsu_no_taizai, amigo, merlín, gowther).
relationship(nanatsu_no_taizai, hermano, merlín, elizabeth).
relationship(nanatsu_no_taizai, enemigo, merlín, zeldris).
relationship(nanatsu_no_taizai, cónyuge, meliodas, elizabeth).
relationship(nanatsu_no_taizai, hermano, meliodas, zeldris).
relationship(nanatsu_no_taizai, amigo, meliodas, ban).
relationship(nanatsu_no_taizai, amigo, meliodas, harlequín).
relationship(nanatsu_no_taizai, amigo, meliodas, diane).
relationship(nanatsu_no_taizai, amigo, meliodas, gowther).
relationship(nanatsu_no_taizai, amigo, meliodas, gilthunder).
relationship(nanatsu_no_taizai, amigo, meliodas, griamore).
relationship(nanatsu_no_taizai, amigo, ban, harlequín).
relationship(nanatsu_no_taizai, amigo, ban, diane).
relationship(nanatsu_no_taizai, amigo, ban, gowther).
relationship(nanatsu_no_taizai, amigo, ban, elizabeth).
relationship(nanatsu_no_taizai, cónyuge, harlequín, diane).
relationship(nanatsu_no_taizai, amigo, harlequín, gowther).
relationship(nanatsu_no_taizai, amigo, harlequín, elizabeth).
relationship(nanatsu_no_taizai, amigo, harlequín, gilthunder).
relationship(nanatsu_no_taizai, amigo, harlequín, griamore).
relationship(nanatsu_no_taizai, amigo, harlequín, hawk).
relationship(nanatsu_no_taizai, amigo, diane, gowther).
relationship(nanatsu_no_taizai, amigo, diane, elizabeth).
relationship(nanatsu_no_taizai, amigo, diane, gilthunder).
relationship(nanatsu_no_taizai, amigo, diane, griamore).
relationship(nanatsu_no_taizai, amigo, diane, hawk).
relationship(nanatsu_no_taizai, amigo, gowther, elizabeth).
relationship(nanatsu_no_taizai, amigo, gowther, gilthunder).
relationship(nanatsu_no_taizai, amigo, gowther, griamore).
relationship(nanatsu_no_taizai, amigo, gowther, hawk).
relationship(nanatsu_no_taizai, amigo, elizabeth, mael).
relationship(nanatsu_no_taizai, amigo, elizabeth, gilthunder).
relationship(nanatsu_no_taizai, amigo, elizabeth, griamore).
relationship(nanatsu_no_taizai, amigo, elizabeth, hawk).
relationship(nanatsu_no_taizai, enemigo, zeldris, escanor).
relationship(nanatsu_no_taizai, enemigo, zeldris, meliodas).
relationship(nanatsu_no_taizai, enemigo, zeldris, ban).
relationship(nanatsu_no_taizai, enemigo, zeldris, harlequín).
relationship(nanatsu_no_taizai, enemigo, zeldris, diane).
relationship(nanatsu_no_taizai, enemigo, zeldris, gowther).
relationship(nanatsu_no_taizai, enemigo, zeldris, elizabeth).
relationship(nanatsu_no_taizai, enemigo, zeldris, mael).
relationship(nanatsu_no_taizai, enemigo, zeldris, gilthunder).
relationship(nanatsu_no_taizai, enemigo, zeldris, griamore).
relationship(nanatsu_no_taizai, enemigo, zeldris, hawk).
relationship(nanatsu_no_taizai, enemigo, zeldris, bartra_liones).
relationship(nanatsu_no_taizai, amigo, mael, escanor).
relationship(nanatsu_no_taizai, amigo, mael, merlín).
relationship(nanatsu_no_taizai, amigo, mael, meliodas).
relationship(nanatsu_no_taizai, amigo, mael, ban).
relationship(nanatsu_no_taizai, amigo, mael, harlequín).
relationship(nanatsu_no_taizai, amigo, mael, diane).
relationship(nanatsu_no_taizai, amigo, mael, gowther).
relationship(nanatsu_no_taizai, amigo, mael, zeldris).
relationship(nanatsu_no_taizai, amigo, gilthunder, escanor).
relationship(nanatsu_no_taizai, amigo, gilthunder, merlín).
relationship(nanatsu_no_taizai, amigo, gilthunder, ban).
relationship(nanatsu_no_taizai, amigo, gilthunder, griamore).
relationship(nanatsu_no_taizai, amigo, gilthunder, hawk).
relationship(nanatsu_no_taizai, amigo, griamore, escanor).
relationship(nanatsu_no_taizai, amigo, griamore, merlín).
relationship(nanatsu_no_taizai, amigo, griamore, ban).
relationship(nanatsu_no_taizai, amigo, griamore, hawk).
relationship(nanatsu_no_taizai, amigo, hawk, merlín).
relationship(nanatsu_no_taizai, amigo, hawk, meliodas).
relationship(nanatsu_no_taizai, amigo, hawk, ban).
relationship(nanatsu_no_taizai, amigo, hawk, mael).
relationship(nanatsu_no_taizai, amigo, hawk, bartra_liones).
relationship(nanatsu_no_taizai, padre, bartra_liones, elizabeth).
relationship(nanatsu_no_taizai, amigo, bartra_liones, escanor).
relationship(nanatsu_no_taizai, amigo, bartra_liones, merlín).
relationship(nanatsu_no_taizai, amigo, bartra_liones, meliodas).
relationship(nanatsu_no_taizai, amigo, bartra_liones, ban).
relationship(nanatsu_no_taizai, amigo, bartra_liones, harlequín).
relationship(nanatsu_no_taizai, amigo, bartra_liones, diane).
relationship(nanatsu_no_taizai, amigo, bartra_liones, gowther).
relationship(nanatsu_no_taizai, amigo, bartra_liones, mael).
relationship(nanatsu_no_taizai, amigo, bartra_liones, gilthunder).
relationship(nanatsu_no_taizai, amigo, bartra_liones, griamore).
relationship(nanatsu_no_taizai, amigo, howzer, escanor).
relationship(nanatsu_no_taizai, amigo, howzer, merlín).
relationship(nanatsu_no_taizai, amigo, howzer, ban).
relationship(nanatsu_no_taizai, amigo, howzer, griamore).
relationship(nanatsu_no_taizai, amigo, howzer, hawk).
relationship(nanatsu_no_taizai, amigo, meliodas, howzer).
relationship(nanatsu_no_taizai, amigo, harlequín, howzer).
relationship(nanatsu_no_taizai, amigo, diane, howzer).
relationship(nanatsu_no_taizai, amigo, gowther, howzer).
relationship(nanatsu_no_taizai, amigo, elizabeth, howzer).
relationship(nanatsu_no_taizai, enemigo, zeldris, howzer).
relationship(nanatsu_no_taizai, amigo, gilthunder, howzer).
relationship(nanatsu_no_taizai, amigo, bartra_liones, howzer).
is_principal(nanatsu_no_taizai, capitán, siete_pecados_capitales).
is_principal(nanatsu_no_taizai, caballero_sagrado, caballeros_sagrados_de_liones).
