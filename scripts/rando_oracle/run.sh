# run.sh <work dir> <save root> [cases.txt]: runs a copy made by build.sh. What it writes is in
# <save root>/z2oracle; LOCALAPPDATA points there, the player's own saves are never opened.
mkdir -p "$2/z2oracle"; save=$(cd "$2" && pwd); [ -z "$3" ] || cp "$3" "$save/z2oracle/cases.txt"
cd "$1" && LOCALAPPDATA="$(cygpath -w "$save")" timeout 110 ./z2oracle.exe < /dev/null > run.log 2>&1
