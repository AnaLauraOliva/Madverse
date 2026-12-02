universe(one_piece).
def_property(one_piece, recompensa, number).
def_property(one_piece, fruta, text).
def_property(one_piece, tipo_fruta, text).
def_property(one_piece, edad, number).
def_property(one_piece, raza, text).
def_property(one_piece, origen, text).
def_property(one_piece, epíteto, text).
def_property(one_piece, estado, text).
def_property(one_piece, haki, text).
def_role(one_piece, capitán).
def_role(one_piece, cocinero).
def_role(one_piece, médico).
def_role(one_piece, navegante).
def_role(one_piece, espadachín).
def_role(one_piece, vicecapitán).
def_role(one_piece, timonel).
def_role(one_piece, francotirador).
def_role(one_piece, carpintero).
def_role(one_piece, arqueólogo).
def_role(one_piece, músico).
def_role(one_piece, almirante).
def_role(one_piece, almirante_de_flota).
def_role(one_piece, vicealmirante).
def_role(one_piece, hostelero).
def_role(one_piece, comandante).
def_role(one_piece, jefe_de_personal).
def_group(one_piece, marina).
def_group(one_piece, cross_guild).
def_group(one_piece, 'big_mom_no_kaizoku-dan').
def_group(one_piece, 'hyakuju_no_kaizoku-dan').
def_group(one_piece, 'akagami_no_kaizoku-dan').
def_group(one_piece, 'mugiwara_no_kaizoku-dan').
def_group(one_piece, yonko).
def_group(one_piece, ejercito_revolucionario).
def_relationship(one_piece, padre).
def_relationship(one_piece, madre).
def_relationship(one_piece, enemigo).
def_relationship(one_piece, aliado).
def_relationship(one_piece, abuelo).
def_relationship(one_piece, hermano).
def_relationship(one_piece, pareja).
def_relationship(one_piece, rival).
def_relationship(one_piece, amigo).
character(one_piece, 'monkey_d._luffy').
character(one_piece, roronoa_zoro).
character(one_piece, vinsmoke_sanji).
character(one_piece, usopp).
character(one_piece, tony_tony_chopper).
character(one_piece, jinbe).
character(one_piece, 'franky_(cutty_flam)').
character(one_piece, brook).
character(one_piece, nami).
character(one_piece, nico_robin).
character(one_piece, 'monkey_d._garp').
character(one_piece, borsalino).
character(one_piece, charlotte_linlin).
character(one_piece, charlotte_katakuri).
character(one_piece, charlotte_pudding).
character(one_piece, figarland_shanks).
character(one_piece, sir_crocodile).
character(one_piece, dracule_mihawk).
character(one_piece, buggy).
character(one_piece, kaido).
character(one_piece, jack).
character(one_piece, king).
character(one_piece, queen).
character(one_piece, shakuyaku).
character(one_piece, silvers_rayleigh).
character(one_piece, 'portgas_d._ace').
character(one_piece, sabo).
character(one_piece, sakazuki).
belongs_to(one_piece, 'monkey_d._luffy', 'mugiwara_no_kaizoku-dan').
belongs_to(one_piece, 'monkey_d._luffy', yonko).
belongs_to(one_piece, roronoa_zoro, 'mugiwara_no_kaizoku-dan').
belongs_to(one_piece, vinsmoke_sanji, 'mugiwara_no_kaizoku-dan').
belongs_to(one_piece, usopp, 'mugiwara_no_kaizoku-dan').
belongs_to(one_piece, tony_tony_chopper, 'mugiwara_no_kaizoku-dan').
belongs_to(one_piece, jinbe, 'mugiwara_no_kaizoku-dan').
belongs_to(one_piece, 'franky_(cutty_flam)', 'mugiwara_no_kaizoku-dan').
belongs_to(one_piece, brook, 'mugiwara_no_kaizoku-dan').
belongs_to(one_piece, nami, 'mugiwara_no_kaizoku-dan').
belongs_to(one_piece, nico_robin, 'mugiwara_no_kaizoku-dan').
belongs_to(one_piece, 'monkey_d._garp', marina).
belongs_to(one_piece, borsalino, marina).
belongs_to(one_piece, sakazuki, marina).
belongs_to(one_piece, charlotte_linlin, 'big_mom_no_kaizoku-dan').
belongs_to(one_piece, charlotte_linlin, yonko).
belongs_to(one_piece, charlotte_katakuri, 'big_mom_no_kaizoku-dan').
belongs_to(one_piece, charlotte_pudding, 'big_mom_no_kaizoku-dan').
belongs_to(one_piece, figarland_shanks, 'akagami_no_kaizoku-dan').
belongs_to(one_piece, figarland_shanks, yonko).
belongs_to(one_piece, sir_crocodile, cross_guild).
belongs_to(one_piece, dracule_mihawk, cross_guild).
belongs_to(one_piece, buggy, cross_guild).
belongs_to(one_piece, buggy, yonko).
belongs_to(one_piece, kaido, 'hyakuju_no_kaizoku-dan').
belongs_to(one_piece, kaido, yonko).
belongs_to(one_piece, jack, 'hyakuju_no_kaizoku-dan').
belongs_to(one_piece, king, 'hyakuju_no_kaizoku-dan').
belongs_to(one_piece, queen, 'hyakuju_no_kaizoku-dan').
belongs_to(one_piece, sabo, ejercito_revolucionario).
has_role(one_piece, 'monkey_d._luffy', capitán).
has_role(one_piece, roronoa_zoro, vicecapitán).
has_role(one_piece, roronoa_zoro, espadachín).
has_role(one_piece, vinsmoke_sanji, cocinero).
has_role(one_piece, usopp, francotirador).
has_role(one_piece, tony_tony_chopper, médico).
has_role(one_piece, jinbe, timonel).
has_role(one_piece, 'franky_(cutty_flam)', carpintero).
has_role(one_piece, brook, músico).
has_role(one_piece, nami, navegante).
has_role(one_piece, nico_robin, arqueólogo).
has_role(one_piece, 'monkey_d._garp', vicealmirante).
has_role(one_piece, borsalino, almirante).
has_role(one_piece, sakazuki, almirante_de_flota).
has_role(one_piece, charlotte_linlin, capitán).
has_role(one_piece, charlotte_katakuri, vicecapitán).
has_role(one_piece, charlotte_pudding, cocinero).
has_role(one_piece, figarland_shanks, capitán).
has_role(one_piece, sir_crocodile, capitán).
has_role(one_piece, dracule_mihawk, capitán).
has_role(one_piece, buggy, capitán).
has_role(one_piece, dracule_mihawk, espadachín).
has_role(one_piece, kaido, capitán).
has_role(one_piece, king, vicecapitán).
has_role(one_piece, shakuyaku, hostelero).
has_role(one_piece, silvers_rayleigh, vicecapitán).
has_role(one_piece, silvers_rayleigh, espadachín).
has_role(one_piece, 'portgas_d._ace', comandante).
has_role(one_piece, sabo, jefe_de_personal).
property(one_piece, 'monkey_d._luffy', recompensa, 3000000000).
property(one_piece, 'monkey_d._luffy', fruta, 'hito_hito_no_mi:_model_nika').
property(one_piece, 'monkey_d._luffy', tipo_fruta, zoan_mítica).
property(one_piece, 'monkey_d._luffy', edad, 19).
property(one_piece, 'monkey_d._luffy', raza, humano).
property(one_piece, 'monkey_d._luffy', origen, east_blue).
property(one_piece, 'monkey_d._luffy', epíteto, mugiwara).
property(one_piece, 'monkey_d._luffy', epíteto, joy_boy).
property(one_piece, 'monkey_d._luffy', estado, vivo).
property(one_piece, 'monkey_d._luffy', haki, kenbunshoku).
property(one_piece, 'monkey_d._luffy', haki, busoshoku).
property(one_piece, 'monkey_d._luffy', haki, haoshoku).
property(one_piece, roronoa_zoro, recompensa, 1111000000).
property(one_piece, roronoa_zoro, edad, 21).
property(one_piece, roronoa_zoro, raza, humano).
property(one_piece, roronoa_zoro, origen, east_blue).
property(one_piece, roronoa_zoro, epíteto, cazador_de_piratas).
property(one_piece, roronoa_zoro, haki, kenbunshoku).
property(one_piece, roronoa_zoro, haki, haoshoku).
property(one_piece, roronoa_zoro, haki, busoshoku).
property(one_piece, vinsmoke_sanji, recompensa, 1032000000).
property(one_piece, vinsmoke_sanji, edad, 21).
property(one_piece, vinsmoke_sanji, raza, humano).
property(one_piece, vinsmoke_sanji, origen, north_blue).
property(one_piece, vinsmoke_sanji, epíteto, kuro_ashi).
property(one_piece, vinsmoke_sanji, estado, vivo).
property(one_piece, vinsmoke_sanji, haki, kenbunshoku).
property(one_piece, vinsmoke_sanji, haki, busoshoku).
property(one_piece, vinsmoke_sanji, haki, haoshoku).
property(one_piece, usopp, recompensa, 500000000).
property(one_piece, usopp, edad, 19).
property(one_piece, usopp, raza, humano).
property(one_piece, usopp, origen, east_blue).
property(one_piece, usopp, epíteto, god).
property(one_piece, usopp, estado, vivo).
property(one_piece, usopp, haki, kenbunshoku).
property(one_piece, tony_tony_chopper, recompensa, 1000).
property(one_piece, tony_tony_chopper, fruta, hito_hito_no_mi).
property(one_piece, tony_tony_chopper, tipo_fruta, zoan).
property(one_piece, tony_tony_chopper, edad, 17).
property(one_piece, tony_tony_chopper, raza, reno).
property(one_piece, tony_tony_chopper, epíteto, amante_del_algodón_de_azúcar).
property(one_piece, tony_tony_chopper, estado, vivo).
property(one_piece, jinbe, recompensa, 1110000000).
property(one_piece, jinbe, edad, 46).
property(one_piece, jinbe, raza, gyojin).
property(one_piece, tony_tony_chopper, origen, isla_drum).
property(one_piece, jinbe, origen, reino_de_ryugu).
property(one_piece, jinbe, epíteto, primer_hijo_del_mar).
property(one_piece, jinbe, estado, vivo).
property(one_piece, jinbe, haki, busoshoku).
property(one_piece, jinbe, haki, kenbunshoku).
property(one_piece, 'franky_(cutty_flam)', recompensa, 394000000).
property(one_piece, 'franky_(cutty_flam)', edad, 36).
property(one_piece, 'franky_(cutty_flam)', raza, cyborg).
property(one_piece, 'franky_(cutty_flam)', origen, south_blue).
property(one_piece, 'franky_(cutty_flam)', epíteto, hombre_de_hierro).
property(one_piece, 'franky_(cutty_flam)', epíteto, el_cyborg).
property(one_piece, 'franky_(cutty_flam)', estado, vivo).
property(one_piece, brook, recompensa, 383000000).
property(one_piece, brook, fruta, yomi_yomi_no_mi).
property(one_piece, brook, tipo_fruta, paramecia).
property(one_piece, brook, edad, 90).
property(one_piece, brook, raza, esqueleto).
property(one_piece, brook, origen, west_blue).
property(one_piece, brook, epíteto, soul_king).
property(one_piece, brook, estado, vivo).
property(one_piece, nami, recompensa, 366000000).
property(one_piece, nami, edad, 20).
property(one_piece, nami, raza, humana).
property(one_piece, nami, origen, east_blue).
property(one_piece, nami, epíteto, gata_ladrona).
property(one_piece, nico_robin, recompensa, 930000000).
property(one_piece, nico_robin, fruta, hana_hana_no_mi).
property(one_piece, nico_robin, tipo_fruta, paramecia).
property(one_piece, nico_robin, edad, 30).
property(one_piece, nico_robin, raza, humana).
property(one_piece, nico_robin, origen, west_blue).
property(one_piece, nico_robin, epíteto, niña_demonio).
property(one_piece, nico_robin, epíteto, luz_de_la_revolución).
property(one_piece, 'monkey_d._garp', edad, 78).
property(one_piece, 'monkey_d._garp', recompensa, 3000000000).
property(one_piece, 'monkey_d._garp', raza, humano).
property(one_piece, 'monkey_d._garp', origen, east_blue).
property(one_piece, 'monkey_d._garp', epíteto, el_puño).
property(one_piece, 'monkey_d._garp', epíteto, héroe_de_la_marina).
property(one_piece, 'monkey_d._garp', estado, vivo).
property(one_piece, 'monkey_d._garp', haki, busoshoku).
property(one_piece, 'monkey_d._garp', haki, kenbunshoku).
property(one_piece, 'monkey_d._garp', haki, haoshoku).
property(one_piece, sakazuki, recompensa, 5000000000).
property(one_piece, sakazuki, fruta, magu_magu_no_mi).
property(one_piece, sakazuki, tipo_fruta, logia).
property(one_piece, sakazuki, edad, 55).
property(one_piece, sakazuki, raza, humano).
property(one_piece, sakazuki, origen, north_blue).
property(one_piece, sakazuki, epíteto, akainu).
property(one_piece, sakazuki, estado, vivo).
property(one_piece, sakazuki, haki, kenbunshoku).
property(one_piece, sakazuki, haki, busoshoku).
property(one_piece, borsalino, recompensa, 3000000000).
property(one_piece, borsalino, fruta, pika_pika_no_mi).
property(one_piece, borsalino, tipo_fruta, logia).
property(one_piece, borsalino, edad, 58).
property(one_piece, borsalino, raza, humano).
property(one_piece, borsalino, origen, north_blue).
property(one_piece, borsalino, epíteto, kizaru).
property(one_piece, borsalino, estado, vivo).
property(one_piece, borsalino, haki, kenbunshoku).
property(one_piece, borsalino, haki, busoshoku).
property(one_piece, charlotte_linlin, recompensa, 4388000000).
property(one_piece, charlotte_linlin, fruta, soru_soru_no_mi).
property(one_piece, charlotte_linlin, tipo_fruta, paramecia).
property(one_piece, charlotte_linlin, edad, 68).
property(one_piece, charlotte_linlin, raza, humana).
property(one_piece, charlotte_linlin, origen, grand_line).
property(one_piece, charlotte_linlin, epíteto, big_mom).
property(one_piece, charlotte_linlin, estado, desconocido).
property(one_piece, charlotte_linlin, haki, kenbunshoku).
property(one_piece, charlotte_linlin, haki, busoshoku).
property(one_piece, charlotte_linlin, haki, haoshoku).
property(one_piece, charlotte_katakuri, recompensa, 1057000000).
property(one_piece, charlotte_katakuri, fruta, mochi_mochi_no_mi).
property(one_piece, charlotte_katakuri, tipo_fruta, paramecia_especial).
property(one_piece, charlotte_katakuri, edad, 48).
property(one_piece, charlotte_katakuri, raza, humano).
property(one_piece, charlotte_katakuri, origen, un_barco).
property(one_piece, charlotte_katakuri, estado, vivo).
property(one_piece, charlotte_katakuri, haki, kenbunshoku).
property(one_piece, charlotte_katakuri, haki, busoshoku).
property(one_piece, charlotte_katakuri, haki, haoshoku).
property(one_piece, charlotte_pudding, fruta, memo_memo_no_mi).
property(one_piece, charlotte_pudding, tipo_fruta, paramecia).
property(one_piece, charlotte_pudding, edad, 16).
property(one_piece, charlotte_pudding, raza, 'mestiza_(humano_y_tres_ojos)').
property(one_piece, charlotte_pudding, origen, totto_land).
property(one_piece, charlotte_pudding, estado, vivo).
property(one_piece, figarland_shanks, recompensa, 4048900000).
property(one_piece, figarland_shanks, edad, 39).
property(one_piece, figarland_shanks, raza, humano).
property(one_piece, figarland_shanks, origen, west_blue).
property(one_piece, figarland_shanks, epíteto, akagami).
property(one_piece, figarland_shanks, estado, vivo).
property(one_piece, figarland_shanks, haki, kenbunshoku).
property(one_piece, figarland_shanks, haki, haoshoku).
property(one_piece, figarland_shanks, haki, busoshoku).
property(one_piece, sir_crocodile, recompensa, 1965000000).
property(one_piece, sir_crocodile, fruta, suna_suna_no_mi).
property(one_piece, sir_crocodile, tipo_fruta, logia).
property(one_piece, sir_crocodile, edad, 46).
property(one_piece, sir_crocodile, raza, humano).
property(one_piece, sir_crocodile, origen, grand_line).
property(one_piece, sir_crocodile, epíteto, sir_crocodile).
property(one_piece, sir_crocodile, epíteto, rey_del_desierto).
property(one_piece, sir_crocodile, estado, vivo).
property(one_piece, sir_crocodile, haki, kenbunshoku).
property(one_piece, sir_crocodile, haki, busoshoku).
property(one_piece, dracule_mihawk, recompensa, 3590000000).
property(one_piece, dracule_mihawk, edad, 43).
property(one_piece, dracule_mihawk, raza, humano).
property(one_piece, dracule_mihawk, epíteto, ojos_de_halcón).
property(one_piece, dracule_mihawk, epíteto, mejor_espadachín_del_mundo).
property(one_piece, dracule_mihawk, epíteto, cazador_de_marines).
property(one_piece, dracule_mihawk, estado, vivo).
property(one_piece, dracule_mihawk, haki, kenbunshoku).
property(one_piece, dracule_mihawk, haki, busoshoku).
property(one_piece, buggy, recompensa, 3189000000).
property(one_piece, buggy, fruta, bara_bara_no_mi).
property(one_piece, buggy, tipo_fruta, paramecia).
property(one_piece, buggy, edad, 39).
property(one_piece, buggy, raza, humano).
property(one_piece, buggy, origen, grand_line).
property(one_piece, buggy, epíteto, payaso).
property(one_piece, buggy, estado, vivo).
property(one_piece, kaido, recompensa, 4611100000).
property(one_piece, kaido, fruta, 'uo_uo_no_mi:_model_seiryu').
property(one_piece, kaido, tipo_fruta, zoan_mítica).
property(one_piece, kaido, edad, 59).
property(one_piece, kaido, raza, oni).
property(one_piece, kaido, epíteto, kaido_de_las_bestias).
property(one_piece, kaido, epíteto, criatura_más_poderosa).
property(one_piece, kaido, estado, desconocido).
property(one_piece, kaido, haki, kenbunshoku).
property(one_piece, kaido, haki, haoshoku).
property(one_piece, kaido, haki, busoshoku).
property(one_piece, jack, recompensa, 1000000000).
property(one_piece, jack, fruta, 'zou_zou_no_mi:_model_mamut').
property(one_piece, jack, tipo_fruta, zoan_prehistórica).
property(one_piece, jack, edad, 28).
property(one_piece, jack, raza, gyojin).
property(one_piece, jack, origen, grand_line).
property(one_piece, jack, epíteto, jack_la_sequía).
property(one_piece, jack, estado, vivo).
property(one_piece, jack, haki, kenbunshoku).
property(one_piece, jack, haki, busoshoku).
property(one_piece, king, recompensa, 1390000000).
property(one_piece, king, fruta, 'ryu_ryu_no_mi:_model_pteranodon').
property(one_piece, king, tipo_fruta, zoan_prehistórica).
property(one_piece, king, edad, 47).
property(one_piece, king, raza, lunarian).
property(one_piece, king, origen, grand_line).
property(one_piece, king, epíteto, king_la_conflagración).
property(one_piece, king, estado, vivo).
property(one_piece, king, haki, kenbunshoku).
property(one_piece, king, haki, busoshoku).
property(one_piece, queen, recompensa, 1320000000).
property(one_piece, queen, fruta, 'ryu_ryu_no_mi:_model_brachiosaurus').
property(one_piece, queen, tipo_fruta, zoan_prehistórica).
property(one_piece, queen, edad, 56).
property(one_piece, queen, raza, cyborg).
property(one_piece, queen, origen, grand_line).
property(one_piece, queen, epíteto, queen_la_plaga).
property(one_piece, queen, estado, desconocido).
property(one_piece, queen, haki, kenbunshoku).
property(one_piece, queen, haki, busoshoku).
property(one_piece, shakuyaku, edad, 64).
property(one_piece, shakuyaku, raza, humano).
property(one_piece, shakuyaku, origen, grand_line).
property(one_piece, shakuyaku, estado, vivo).
property(one_piece, shakuyaku, haki, kenbunshoku).
property(one_piece, silvers_rayleigh, edad, 78).
property(one_piece, silvers_rayleigh, raza, humano).
property(one_piece, silvers_rayleigh, epíteto, rey_oscuro).
property(one_piece, silvers_rayleigh, estado, vivo).
property(one_piece, silvers_rayleigh, haki, kenbunshoku).
property(one_piece, silvers_rayleigh, haki, busoshoku).
property(one_piece, silvers_rayleigh, haki, haoshoku).
property(one_piece, 'portgas_d._ace', recompensa, 550000000).
property(one_piece, 'portgas_d._ace', fruta, mera_mera_no_mi).
property(one_piece, 'portgas_d._ace', tipo_fruta, logia).
property(one_piece, 'portgas_d._ace', edad, 20).
property(one_piece, 'portgas_d._ace', raza, humano).
property(one_piece, 'portgas_d._ace', origen, south_blue).
property(one_piece, 'portgas_d._ace', epíteto, puño_de_fuego).
property(one_piece, 'portgas_d._ace', estado, fallecido).
property(one_piece, 'portgas_d._ace', haki, kenbunshoku).
property(one_piece, 'portgas_d._ace', haki, busoshoku).
property(one_piece, 'portgas_d._ace', haki, haoshoku).
property(one_piece, sabo, fruta, mera_mera_no_mi).
property(one_piece, sabo, tipo_fruta, logia).
property(one_piece, sabo, edad, 22).
property(one_piece, sabo, raza, humano).
property(one_piece, sabo, origen, east_blue).
property(one_piece, sabo, epíteto, entei).
property(one_piece, sabo, estado, vivo).
property(one_piece, sabo, haki, kenbunshoku).
property(one_piece, sabo, haki, busoshoku).
property(one_piece, nami, estado, vivo).
property(one_piece, nico_robin, estado, vivo).
property(one_piece, roronoa_zoro, estado, vivo).
relationship(one_piece, enemigo, 'monkey_d._luffy', charlotte_linlin).
relationship(one_piece, enemigo, 'monkey_d._luffy', kaido).
relationship(one_piece, abuelo, 'monkey_d._luffy', 'monkey_d._garp').
relationship(one_piece, hermano, 'monkey_d._luffy', sabo).
relationship(one_piece, hermano, 'monkey_d._luffy', 'portgas_d._ace').
relationship(one_piece, enemigo, roronoa_zoro, king).
relationship(one_piece, rival, roronoa_zoro, dracule_mihawk).
relationship(one_piece, enemigo, vinsmoke_sanji, queen).
relationship(one_piece, enemigo, jinbe, charlotte_linlin).
relationship(one_piece, aliado, jinbe, 'portgas_d._ace').
relationship(one_piece, padre, 'franky_(cutty_flam)', queen).
relationship(one_piece, abuelo, 'monkey_d._garp', sabo).
relationship(one_piece, abuelo, 'monkey_d._garp', 'portgas_d._ace').
relationship(one_piece, enemigo, sakazuki, 'monkey_d._luffy').
relationship(one_piece, enemigo, sakazuki, 'portgas_d._ace').
relationship(one_piece, enemigo, borsalino, 'monkey_d._luffy').
relationship(one_piece, madre, charlotte_linlin, charlotte_katakuri).
relationship(one_piece, madre, charlotte_linlin, charlotte_pudding).
relationship(one_piece, enemigo, charlotte_linlin, nami).
relationship(one_piece, aliado, charlotte_linlin, kaido).
relationship(one_piece, enemigo, charlotte_katakuri, 'monkey_d._luffy').
relationship(one_piece, hermano, charlotte_katakuri, charlotte_pudding).
relationship(one_piece, amigo, figarland_shanks, 'monkey_d._luffy').
relationship(one_piece, amigo, figarland_shanks, silvers_rayleigh).
relationship(one_piece, aliado, sir_crocodile, nico_robin).
relationship(one_piece, enemigo, sir_crocodile, 'monkey_d._luffy').
relationship(one_piece, aliado, sir_crocodile, dracule_mihawk).
relationship(one_piece, aliado, sir_crocodile, buggy).
relationship(one_piece, aliado, dracule_mihawk, buggy).
relationship(one_piece, pareja, shakuyaku, silvers_rayleigh).
relationship(one_piece, hermano, sabo, 'portgas_d._ace').
is_principal(one_piece, capitán, cross_guild).
is_principal(one_piece, capitán, 'big_mom_no_kaizoku-dan').
is_principal(one_piece, capitán, 'hyakuju_no_kaizoku-dan').
is_principal(one_piece, capitán, 'akagami_no_kaizoku-dan').
is_principal(one_piece, capitán, 'mugiwara_no_kaizoku-dan').
is_principal(one_piece, cocinero, cross_guild).
is_principal(one_piece, cocinero, 'big_mom_no_kaizoku-dan').
is_principal(one_piece, cocinero, 'hyakuju_no_kaizoku-dan').
is_principal(one_piece, cocinero, 'akagami_no_kaizoku-dan').
is_principal(one_piece, cocinero, 'mugiwara_no_kaizoku-dan').
is_principal(one_piece, médico, marina).
is_principal(one_piece, médico, cross_guild).
is_principal(one_piece, médico, 'big_mom_no_kaizoku-dan').
is_principal(one_piece, médico, 'hyakuju_no_kaizoku-dan').
is_principal(one_piece, médico, 'akagami_no_kaizoku-dan').
is_principal(one_piece, médico, 'mugiwara_no_kaizoku-dan').
is_principal(one_piece, navegante, 'mugiwara_no_kaizoku-dan').
is_principal(one_piece, navegante, cross_guild).
is_principal(one_piece, navegante, 'akagami_no_kaizoku-dan').
is_principal(one_piece, vicecapitán, 'big_mom_no_kaizoku-dan').
is_principal(one_piece, vicecapitán, 'hyakuju_no_kaizoku-dan').
is_principal(one_piece, vicecapitán, 'akagami_no_kaizoku-dan').
is_principal(one_piece, vicecapitán, 'mugiwara_no_kaizoku-dan').
is_principal(one_piece, carpintero, 'mugiwara_no_kaizoku-dan').
is_principal(one_piece, almirante, marina).
is_principal(one_piece, almirante_de_flota, marina).
is_principal(one_piece, vicealmirante, marina).
is_principal(one_piece, jefe_de_personal, ejercito_revolucionario).
