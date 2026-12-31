#!/bin/bash
# script para devolver las notas donde se encuentran
# los servicios de un nmap y lo guarde en obsidian por nombre
# ademas de permitir buscar a traves de un pivoting

#===========================================
#ejemplo: ./Vector.sh ruta/Version_Layover.nmap 
#ejemplo: ./Vector.sh ip
#ejemplo: ./Vector.sh 445 usuarios spry paswword (proximamente)
#===========================================

vault="$HOME/Documentos/Obsidian Vault (2)/Obsidian Vault"
Target="${1}"
etapa="enum"

# chekea si es ip y hace el nmap
if   echo "${Target}" | grep -qE '^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$' ; then
    echo "Ingresar nombre de maquina con ip '${Target}':"
    read -r nombre
    if [[ -n ${nombre} ]] ; then
        mkdir $HOME/Escritorio/HTB/maquinas/${nombre}
	    mkdir $HOME/Escritorio/HTB/maquinas/${nombre}/nmap
	    mkdir $HOME/Escritorio/HTB/maquinas/${nombre}/script 
	    cd $HOME/Escritorio/HTB/maquinas/${nombre}/nmap/
	    nmap -Pn -n -p- -T4 --min-rate 3000 ${Target} -oA ${nombre}
        puertos_open=$(cat $HOME/Escritorio/HTB/maquinas/${nombre}/nmap/${nombre}.nmap | grep open | grep -v Warning | awk -F'/' '{print $1}' | paste -sd,)
	    nmap -Pn -n -p ${puertos_open} ${Target} -sV --version-intensity 9 -oA Version_${nombre} > /dev/null
        Target=$HOME/Escritorio/HTB/maquinas/${nombre}/nmap/Version_${nombre}.nmap
        searchsploit --nmap $HOME/Escritorio/HTB/maquinas/${nombre}/nmap/Version_${nombre}.xml
    else 
        echo "Debe ingresar un nombre valido"
        exit 1
    fi
fi

# si no existe o no es .nmap, corta
if [[ ! -f "$Target" ]] || [[ "$Target" != *'.nmap' ]] ; then
    echo "==================================="
    echo "= No hay un archivo .nmap cargado ="
    echo "==================================="
    exit 1
fi



# puertos abiertos, sin el parentesis, sin el ? y sin el ssl/
lista=$(grep -E '^[0-9]+/.* open ' "$Target" | sed 's/(.*//' | sed 's/?$//' | sed 's/ssl\///')

if [[ -z "$lista" ]] ; then
    echo "No hay puertos abiertos en $Target"
    exit 1
fi

# me paro en el vault, asi las rutas salen cortas
cd "$vault" || exit 1

echo "$lista" | while read -r puerto estado servicio version; do
    # si en mis notas tiene otro nombre, lo agrego
    extra=""
    case "$servicio" in
        ms-wbt-server)              extra="rdp" ;;
        microsoft-ds|netbios-ssn)   extra="smb" ;;
        ms-sql-s)                   extra="mssql" ;;
        wsman)                      extra="winrm" ;;
        msrpc)                      extra="rpc" ;;
        domain)                     extra="dns" ;;
        kerberos-sec)               extra="kerberos" ;;
    esac
    nombre="${extra:-$servicio}"

    # tag del puerto o tag del servicio
    tags="(#$puerto|#$nombre)( |$)"

    echo
    echo "==================================="
    echo "= $puerto - $nombre $version"
    echo "==================================="
    echo "--- 1. Nota del servicio"
    grep -rlE --include="*.md" "$tags" Servicios
    echo "--- 2. Herramientas"
    grep -rlE --include="*.md" "$tags" Herramientas
    echo "--- 3. Pentest"
    grep -rlE --include="*.md" "$tags" Pentest
    echo "--- 4. Relacionado"
    obsidian-rag search "$puerto $servicio $extra $version $etapa" -n 5
done

