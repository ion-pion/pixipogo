# Toor7 W1, from sources. Needs: OLLX 14 (native, from github.com/ion-pion/toor7, ollx14), clang and wasm-ld, python3.
#   sh build.sh F4SRC OLLX      F4SRC = the folder src of Toor7-F4.tar.gz (toor7/fedora-f4); the 9 modules here replace theirs
set -e
F4=$(realpath "$1"); OLLX=$(realpath "$2"); HERE=$(dirname "$(realpath "$0")"); O=$HERE/o
rm -rf "$O"; mkdir "$O"; cp "$F4"/*.Mod "$O"; cp "$HERE"/*.Mod "$O"; cd "$O"
"$OLLX" $(for m in $(cat ../list.txt); do echo $m.Mod; done)
F="--target=wasm32 -O2 -msimd128 -mbulk-memory -mnontrapping-fptoint -w"
for f in *.ll; do clang $F -c $f -o $f.o; done
clang $F -fno-builtin -ffreestanding -c ../glue.c -o glue.o
wasm-ld --no-entry --gc-sections -z stack-size=1048576 --export=main --export=Motor2.Turn --export=web_fb --export=web_in --export=web_pic --export=web_paint --export=web_size *.o -o toor7.wasm --allow-undefined
python3 -c "import base64; h = open('../page.html').read().replace('/*WASM*/', base64.b64encode(open('toor7.wasm', 'rb').read()).decode()); open('../index.html', 'w').write(h)"
echo "index.html is ready"
