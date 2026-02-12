import pokebase as pb

nomStat = ['HP', 'Atk', 'Def', 'SpA', 'SpD', 'Spe']

def get_pokemon_info(pokemon_nombre):
    """
    Consigue la informacion de un pokemon dado el nombre
    Args:
        pokemon_nombre (str): El nombre del pokemon
    Returns:
        dict: Un diccionario con la informacion del pokemon
    """
    try:
        nombre_limpio = pokemon_nombre.strip().lower()
        p = pb.pokemon(nombre_limpio)

    except Exception as e:
        print(f"No se encontro el pokemon '{pokemon_nombre}'")
    return p;

def validar_equipo(equipo):
    """
    Valida que toods los pokemon del equipo tengan
    habilidades y movimientos legales
    Args:
        equipo (list): Lista de diccionarios del equipo
    """
    reporte_mons = ""
    reporte_obj = ""
    reporte_final = ""
    objetos = []
    for pokemon in equipo:
        reporte_mons += f"Pokemon: {pokemon['nombre']}\n"
        try:
            if(pokemon['objeto'] != "" and pokemon['objeto'] in objetos):
                reporte_obj += f"Objeto \"{pokemon['objeto']}\" repetido\n"
            else:
                objetos.append(pokemon['objeto'])
                
            p = get_pokemon_info(pokemon['nombre'])

            # Validar habilidad
            habilidad_legal = False
            # Arreglé esto, me daba pereza cambiar el for por un while porque es muy comodo asi
            # fallaba porque pokebase usa guiones en vez de espacios y estan en minusculas
            # el metodo replace() de la clase string cambia todas las apariciones del primer substring por el segundo
            habilidad_limpia = (pokemon['habilidad'].lower()).replace(" ","-")
            #print(f"Habilidad a validar: '{habilidad_limpia}'")
            for habilidad in p.abilities:
                if habilidad_limpia == habilidad.ability.name:
                    habilidad_legal = True
                    break
            
            if not habilidad_legal:
                reporte_mons += f"  Habilidad ilegal: {pokemon['habilidad']}\n"
            
            # Validar movimientos
            movimiento_legal = [False]*4
            movimientos_limpios = [(mov.lower()).replace(" ","-") for mov in pokemon['movimientos']]

            for move in p.moves:
                move_name = move.move.name
                for i in range(pokemon['cantidad_movimientos']):
                    if movimientos_limpios[i] == move_name:
                        movimiento_legal[i] = True
            
            for i in range(pokemon['cantidad_movimientos']):
                if not movimiento_legal[i]:
                    reporte_mons += f"  {pokemon['nombre']} no aprende \"{pokemon['movimientos'][i]}\" en ninguna generacion\n"

            # Validar EVs
            suma_ev = 0
            for pos,ev in enumerate(pokemon['evs']):
                suma_ev += ev
                if(ev > 252):
                    reporte_mons += f"    EV {nomStat[pos]}: {ev} > 252 \n"
            if(suma_ev > 508):
                reporte_mons += f"  EVs ilegales: total de {suma_ev} EVs > 508 \n"

            # Validar IVs
            suma_iv = 0
            for pos,iv in enumerate(pokemon['ivs']):
                suma_iv += iv
                if(iv > 31):
                    reporte_mons += f"    IV {nomStat[pos]}: {iv} > 31 \n"
            if (suma_iv > 186):
                reporte_mons += f"  IVs ilegales: total de {suma_iv} IVs > 186 \n"
            
        except Exception as e:
            print(f"Error al validar el pokemon '{pokemon['nombre']}': {e}")
            
    if(reporte_obj != ""):
        reporte_obj += "Si esta activa la \"item clause\" habria que cambiar los objetos repetidos\n"
    reporte_final = reporte_mons + reporte_obj
    return reporte_final