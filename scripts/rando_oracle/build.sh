# build.sh <tail> <work dir>: a private copy of the original that runs tails/<tail>.gml at its
# start and quits. game/, tools/ and extracted/ are not in git: in a second worktree set Z2_ROOT to the
# folder that has them. It has its own name, so it saves in its own folder and not in %LOCALAPPDATA%/ZALiA.
set -e
here=$(cd "$(dirname "$0")" && pwd); root=${Z2_ROOT:-$(cd "$here/../.." && pwd)}; mkdir -p "$2/gml"; work=$(cd "$2" && pwd)
cat "$root/extracted/code/gml_Script_obj_start_Create.gml" "$here/tails/$1.gml" > "$work/gml/gml_Script_obj_start_Create.gml"
ORACLE_DIR=$(cygpath -m "$work") ORACLE_NAME=z2oracle "$root/tools/UTMT_CLI/UndertaleModCli.exe" load "$(cygpath -m "$root/game/data.win")" \
  --scripts "$(cygpath -m "$here/patch.csx")" --output "$(cygpath -m "$work/data.win")" < /dev/null
cp "$root/game/ZALiA.exe" "$work/z2oracle.exe"
cp -r "$root"/game/{D3DX9_43.dll,gmsched.dll,options.ini,other,ow_tile_data,rm_tile_data,audiogroup1.dat,audiogroup2.dat} "$work/"
