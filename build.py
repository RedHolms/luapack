# lua pack build tool
# requires pip modules:
#  - luaparser

import os
import shutil
import luaparser

# result to out.lua
OUT = open("out.lua", "wt+")

OUT.write(open(".luapack/prefix.lua").read())

def scandir(dirPath: str) -> list[str]:
  result = []

  for root, _, files in os.walk(dirPath):
    for file in files:
      result.append(os.path.join(root, file))

  return result

sources = scandir("src") + scandir("libs")

OUT.write("\n-- MODULES BEGIN\n")

for module in sources:
  code = open(module).read()
  
  luaPath = module.replace('\\', '/').rstrip(".lua")

  if luaPath.startswith("libs/"):
    luaPath = luaPath[5:]

  OUT.write("__LUAPACK_MODULES[\"")
  OUT.write(luaPath)
  OUT.write("\"]={code=\"")
  
  for char in code:
    match char:
      case '\r':
        OUT.write("\\r")
      case '\n':
        OUT.write("\\n")
      case '\t':
        OUT.write("\\t")
      case '\"':
        OUT.write("\\\"")
      case '\\':
        OUT.write("\\\\")
      case _:
        OUT.write(char)

  OUT.write("\"}\n")

OUT.write("-- MODULES END\n\n")

OUT.write(open(".luapack/postfix.lua").read())

OUT.flush()
OUT.close()

shutil.copyfile("out.lua", "C:\\Games\\dark-p gta x smoke\\moonloader\\out.lua")
