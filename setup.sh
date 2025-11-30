for i in $(seq -w 1 12); do
    cp -r template "day_$i"
    sed -i '' "s/package template/package day_$i/" "day_$i/main.odin"
done
