/*Compilación: g++ ./lex.yy.cc -std=c++11 -O3 $(python3 -m pybind11 --includes) $(python3-config --ldflags --embed) -o pokeapp*/
%option noyywrap
/*----- Seccion de Declaraciones ----------------*/
%{
#include <iostream>
#include <string>
#include <fstream>
#include <pybind11/embed.h> // everything needed for embedding
#include <pybind11/stl.h>

namespace py = pybind11;
using namespace std;

ifstream fichero;
const int MAX_MON = 6;

struct Mon {
    string mote = "";
    string nombre;
    char genero;
    string objeto;
    int nivel = 100;
    string habilidad;
    bool shiny;
    int evs[6] = {0,0,0,0,0,0};
    int ivs[6] = {31,31,31,31,31,31};
    string tera;
    string naturaleza = "Neutra";
    int felicidad = 255;
    int cantidad_movimientos = 0;
    string movimientos[4];
};

Mon mon;
Mon equipo[MAX_MON];
int analizados = 0;
bool nombreObtenido = false;

string nomStats[6] = {"HP","Atk","Def","SpA","SpD","Spe"}, cad;

int hashStat(string s);
void imprimirMon();
void excepcionMon(string &s);
string rtrim(const string &s);
string ltrim(const string &s);
string trim(const string &s);

%}
PALABRA     [a-zA-Z]+
TEXTO       [a-zA-Z0-9., -]+
NUMERO      [0-9]+
GENERO      \([MF]\)
OBJETO      @.+
%%
    /*----- Seccion de Reglas ----------------*/
    /* Género */
{GENERO} {
    cad = yytext;
    mon.genero = cad[1];
    }   
    /* Item */
{OBJETO}    {
    cad = yytext;
    cad = cad.substr(1);
    mon.objeto = trim(cad);
    }
    /* Habilidad */
^Ability:[ ]{TEXTO} {
    cad = yytext;
    cad = rtrim(cad);
    mon.habilidad = cad.substr(9,cad.length()-9);
    }
    /* Nivel */
^Level:[ ]{NUMERO} {
    cad = yytext;
    mon.nivel = stoi(cad.substr(7,cad.length()-7));
    }
    /* Shiny */
^Shiny:[ ]{PALABRA} {
    mon.shiny = true;
    }
    /* EVs */
^EVs:[ ]({TEXTO}"/")*{TEXTO} {
    cad = yytext;
    string token, stat;
    int valor;
    cad = cad.substr(5,cad.length()-5);
    int pos = cad.find('/'), espacio;
    while(pos != string::npos) {
        token = cad.substr(0,pos);
        espacio = token.find(' ');
        valor = stoi (token.substr(0,espacio));
        stat = token.substr(espacio+1,token.length()-espacio-2);
        mon.evs[hashStat(stat)] = valor;
        cad = cad.substr(pos+2,cad.length()-pos-2);
        pos = cad.find('/');
    }

    espacio = cad.find(' ');
    valor = stoi (cad.substr(0,espacio));
    stat = cad.substr(espacio+1,cad.length()-espacio-3);
    mon.evs[hashStat(stat)] = valor;
    }
    /* IVs */
^IVs:[ ]({TEXTO}"/")*{TEXTO} {
    cad = yytext;
    string token, stat;
    int valor;
    cad = cad.substr(5,cad.length()-5);
    int pos = cad.find('/'), espacio;
    while(pos != string::npos) {
        token = cad.substr(0,pos);
        espacio = token.find(' ');
        valor = stoi (token.substr(0,espacio));
        stat = token.substr(espacio+1,token.length()-espacio-2);
        mon.ivs[hashStat(stat)] = valor;
        cad = cad.substr(pos+2,cad.length()-pos-2);
        pos = cad.find('/');
    }

    espacio = cad.find(' ');
    valor = stoi(cad.substr(0,espacio));
    stat = cad.substr(espacio+1,cad.length()-espacio-3);
    mon.ivs[hashStat(stat)] = valor;
    }
    /* Tera */
^Tera[ ]Type:[ ]{PALABRA} {
    cad = yytext;
    mon.tera = cad.substr(11,cad.length()-11);
    }
    /* Felicidad */
^Happiness:[ ]{NUMERO} {
    cad = yytext;
    mon.felicidad = stoi(cad.substr(11,cad.length()-11));
    }
    /* Naturaleza */
^{PALABRA}[ ]Nature[ ]* {
    cad = yytext;
    mon.naturaleza = cad.substr(0,cad.length()-9);
    }
    /* Movimiento */
^-[ ]{TEXTO} {
    cad = yytext;
    cad = rtrim(cad);
    if (mon.cantidad_movimientos < 4) {
        mon.movimientos[mon.cantidad_movimientos] = cad.substr(2,cad.length()-2);
        mon.cantidad_movimientos++;
    }
    }
    /* Mote */
^{TEXTO}[ ]\([a-zA-Z0-9. -]{2,}\) {
    if(!nombreObtenido){
        cad = yytext;
        int pos = cad.find_last_of('(')-1;
        mon.mote = cad.substr(0,pos);
        mon.nombre = cad.substr(pos+2,cad.length()-pos-3);
        excepcionMon(mon.nombre);
        nombreObtenido = true;
    }
    }
    /* Sin mote */
^{TEXTO} {
    if(!nombreObtenido){
        mon.nombre = yytext;
        mon.nombre = rtrim(mon.nombre);
        excepcionMon(mon.nombre);
        nombreObtenido = true;
    }
    }
    /* Nuevo Mon */
^\n {// Guardar struct al vector y reiniciar struct
    if (analizados < MAX_MON) {
        equipo[analizados] = mon;
        analizados++;
        mon = Mon();
        nombreObtenido = false;
    }
    }
    /* Default */
[ ] {}
\n {}

%%
/*----- Seccion de Procedimientos --------*/
int hashStat(string s) {
    if (s == "HP") return 0;
    else if (s == "Atk") return 1;
    else if (s == "Def") return 2;
    else if (s == "SpA") return 3;
    else if (s == "SpD") return 4;
    else if (s == "Spe") return 5;
    else return -1;
}

void imprimirMon(Mon mon) {
    cout << "Mote: " << mon.mote << endl;
    cout << "Nombre: " << mon.nombre << endl;
    cout << "Genero: " << mon.genero << endl;
    cout << "Objeto: " << mon.objeto << endl;
    cout << "Nivel: " << mon.nivel << endl;
    cout << "Habilidad: " << mon.habilidad << endl;
    cout << "Shiny: " << (mon.shiny ? "Si" : "No") << endl;
    cout << "EVs: ";
    for (int i = 0; i < 6; i++) {
        cout << mon.evs[i] << " " << nomStats[i] << " ";
    }  
    cout << endl;
    cout << "IVs: ";
    for (int i = 0; i < 6; i++) {
        cout << mon.ivs[i] << " " << nomStats[i] << " ";
    }  
    cout << endl;
    cout << "Naturaleza: " << mon.naturaleza << endl;
    if( mon.tera != ""){
        cout << "Tera: " << mon.tera << endl;   
    }
    cout << "Felicidad: " << mon.felicidad << endl;
    cout << "Movimientos: " << endl;
    for (int i = 0; i < mon.cantidad_movimientos; i++) {
        cout << "   -" << mon.movimientos[i] << endl;
    }
    cout << endl;
}

/* Manejo de excepciones en nombres de Pokémon que no coinciden con los de la API*/
void excepcionMon(string &s) {
    if(s == "Shaymin"){
        s = "Shaymin-land";
    }
    else if(s == "Thundurus"){
        s = "Thundurus-incarnate";
    }
    else if(s == "Landorus"){
        s = "Landorus-incarnate";
    }
    else if(s == "Enamorus"){
        s = "Enamorus-incarnate";
    }
    else if(s == "Tornadus"){
        s = "Tornadus-incarnate";
    }
    else if(s == "Necrozma-Dawn-Wings"){
        s = "Necrozma-dawn";
    }
    else if(s == "Necrozma-Dusk-Mane"){
        s = "Necrozma-dusk";
    }
    else if(s == "Sinistea-Antique"){
        s = "Sinistea";
    }
    else if(s == "Polteageist-Antique"){
        s = "Polteageist";
    }
    else if(s == "Zygarde-10%"){
        s = "Zygarde-10";
    }
    else if(s == "Zygarde"){
        s = "Zygarde-50";
    }
    else if(s == "Poltchageist-Artisan"){
        s = "Poltchageist";
    }
    else if(s == "Sinistcha-Masterpiece"){
        s = "Sinistcha";
    }
    else if(s == "Meloetta"){
        s = "Meloetta-aria";
    }
    else if(s == "Palafin"){
        s = "Palafin-hero";
    }
}

string rtrim(const string &s) {
    size_t end = s.find_last_not_of(" \t\n\r");
    return (end == string::npos) ? "" : s.substr(0, end + 1);
}

string ltrim(const string &s) {
    size_t start = s.find_first_not_of(" \t\n\r");
    return (start == string::npos) ? "" : s.substr(start);
}

string trim(const string &s) {
    return ltrim(rtrim(s));
}

int main (int argc, char *argv[])
{
    if (argc == 2)
    {
        fichero.open(argv[1]);
        if (!fichero)
        {
            cout << "Error de lectura" << endl;
            exit (1);
        }
    }
    else {
        cerr << "Uso: " << argv[0] << " mon.txt " << endl;
        cerr << "Para cambiar los pokemon, editar mon.txt con un nuevo equipo hecho en Showdown" << endl;
        exit(1);
    }

    yyFlexLexer flujo (&fichero,0);
    flujo.yylex();
    if (analizados < 6) {
        equipo[analizados] = mon;
        analizados++;
        mon = Mon();
    }
    for (int i = 0; i < analizados; i++) {
        imprimirMon(equipo[i]);
    }

    py::scoped_interpreter guard{};

    try{
        py::module_ sys = py::module_::import("sys");
        sys.attr("path").attr("append")("./API");
        py::module_ api = py::module::import("pokeapi");
        
        // Conversion
        py::list py_equipo;
        for (int i = 0; i < analizados; i++) {
            py::dict dihh;
            
            dihh["mote"] = equipo[i].mote;
            dihh["nombre"] = equipo[i].nombre;
            dihh["genero"] = equipo[i].genero;
            dihh["objeto"] = equipo[i].objeto;
            dihh["nivel"] = equipo[i].nivel;
            dihh["habilidad"] = equipo[i].habilidad;
            dihh["shiny"] = equipo[i].shiny;
            dihh["naturaleza"] = equipo[i].naturaleza;
            dihh["tera"] = equipo[i].tera;
            dihh["felicidad"] = equipo[i].felicidad;
            dihh["cantidad_movimientos"] = equipo[i].cantidad_movimientos;

            py::list movimientos;
            for(int j = 0; j < equipo[i].cantidad_movimientos; j++){
                movimientos.append(equipo[i].movimientos[j]);
            }
            dihh["movimientos"] = movimientos;

            py::list ivs, evs;
            for(int j = 0; j < 6; j++){
                ivs.append(equipo[i].ivs[j]);
                evs.append(equipo[i].evs[j]);
            }
            dihh["ivs"] = ivs;
            dihh["evs"] = evs;

            py_equipo.append(dihh);
        }

        // Validacion en python
        py::object resultado = api.attr("validar_equipo")(py_equipo);

        string report = resultado.cast<string>();

        cout << "------- Ilegalidades -------" << endl;
        cout << report << endl;
        cout << "----------------------------" << endl;

    } catch (py::error_already_set& e) {
        std::cerr << "Python error: " << e.what() << std::endl;
    }
    return 0;
}