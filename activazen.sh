#!/bin/bash
clear

CR="\e[0;31m"; CG="\e[0;32m"
CY="\e[0;33m"; CB="\e[0;34m"
CP="\e[0;35m"; CC="\e[0;36m"
NC="\e[0m"
ERR="${CR}[ ERR ]$NC"
 OK="${CG}[ OK ]$NC"
INF="${CB}[ INF ]$NC"

WORK_DIR=$(pwd)
BASE_DIR="/usr/share/zentyal"
# BASE_DIR="./tests"

# Argumento y valor
ARG1=$1; VAL1=$2

SERVER_VERSION=`dpkg -l|grep zentyal-core | awk '{print $3}' | cut -d'.' -f1`
SUPPORT_VERSION="6|7|8|10"

if [[ "$ARG1" == "test" ]]; then
  # Variables para testear
  CHECK_LICENSE="./tests/check_license"
  ENABLE_LICENSE="./tests/enable_license"
  SERVER_VERSION="$VAL1"
  CHECK_LICENSE_REMPLACE="./file/$SERVER_VERSION/usr-share-zentyal/check_license.sh"
  ENABLE_LICENSE_REMPLACE="./file/$SERVER_VERSION/usr-share-zentyal/enable_license.sh"
else
  # Variables para activación
  CHECK_LICENSE="$BASE_DIR/check_license"
  ENABLE_LICENSE="$BASE_DIR/enable_license"
  CHECK_LICENSE_REMPLACE="./file/$SERVER_VERSION/usr-share-zentyal/check_license.sh"
  ENABLE_LICENSE_REMPLACE="./file/$SERVER_VERSION/usr-share-zentyal/enable_license.sh"
fi

#################################################
# FUNCIONES
#################################################

# Comprobar si esá soportada la versión de Z3nty4l'
f_check_support(){
  if [[ ! "$VAL1" =~ ^($SUPPORT_VERSION)$ ]]; then
    echo -e "$ERR Solo está soportado Z3nty4l ${CB}6.x, 7.x, 8.x$NC\n"
    exit 1
  fi
}

# Comprobar si la activacion seleccionada conicide con la instalada
f_check_version(){
  if [[ $VAL1 != $SERVER_VERSION ]]; then
    echo -e "$ERR La version $CB$VAL1.x$NC no coincide con Z3nty4l $CB$SERVER_VERSION.x$NC instalado\n"
    exit 1
  fi
}

# Salvar los archivos 'check_license, enable_license'
f_backup(){
  for i in "$CHECK_LICENSE" "$ENABLE_LICENSE"; do
    if [[ ! -f "$i.ori" ]]; then
      echo -e "$INF Salvando $CY$i$NC"
      cp -v $i{,.ori}
    fi
  done  
}

# Remplazar los archivos 'check_license, enable_license'
f_remplace(){
  echo -e "\n$INF Remplazando archivos ..."

  cp -v $CHECK_LICENSE_REMPLACE  ${CHECK_LICENSE}
  cp -v $ENABLE_LICENSE_REMPLACE ${ENABLE_LICENSE}

  echo -e "\n $INF Archivos remplazados:"
  echo -e "$CY$(ls -lh ./*_license)$NC"
  exit 0
}


#################################################
# PARAMETROS
#################################################

# Option help
# ===============================================
if [[ "$ARG1" == "help" ]] || [[ "$ARG1" == "" ]]; then
echo -e "
=================================================
                    Activazen
=================================================

Script BASH para remplazar archivo original del 'Z3nty4l'
Versiones soportada ${CB}6.x, 7.x, 8.x$NC

Uso:$CB ./activazen.sh ${CC}[OPTION]$NC \n
${CC}OPTIONS
  ${CG}activate <version>$NC \tActivar la version de Z3nty4l
  ${CG}test <version>$NC \tTestear la activación
  ${CG}help${NC}      \t\tMostrar esta ayuda y salir

${CY}NOTE:$NC
  ${CG}version$NC Es el primer número para activar. Ejemplo, para activar 
  la versión 6.0, 6.1, 6.2, ejecute: ${CG}./activazen.sh activate 6$NC"
 exit 0
fi

# Option activate
# ===============================================
if [[ "$ARG1" == "activate" ]]; then
  echo -e "================================================="
  echo -e "${CG}Activando Zentyal ${CB}$SERVER_VERSION.x${NC} ..."
  echo -e "=================================================\n"

  f_check_version
  f_check_support
  f_backup    
  f_remplace

fi

# Option test
# ===============================================
if [[ "$ARG1" == "test" ]]; then
  echo -e "================================================="
  echo -e "${CG}Probando activación de Zentyal ${CB}$2.x${NC} ..."
  echo -e "=================================================\n"
    
  # Crear estructura de directorio 'tests'
  cd "$WORK_DIR"
  rm -rf "./tests"
  mkdir -p "./tests"
  touch ./tests/{check,enable}_license
  
  f_check_version
  f_check_support
  f_backup
  f_remplace
fi
exit 0