import glob
out = "".join(open(f, encoding="utf-8").read() for f in sorted(glob.glob("src/*.lua")))
open("dist/main.lua", "w", encoding="utf-8").write(out)
print("dist/main.lua built")
