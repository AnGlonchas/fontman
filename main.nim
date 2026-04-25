import os, strformat, tables, json, strutils

# Variables and constants

type Command = proc()

let 
  programDir: string = paramStr(0)

var
  systemDir: string
  mode: string
  arg1: string

# Parameter parsing

if paramCount() == 1:
  mode = paramStr(1)

if paramCount() == 2:
  mode = paramStr(1)
  arg1 = paramStr(2)

# Internal functions

proc saveData() =
  let data = %*{
    "systemDir": systemDir
  }

  writeFile("save.json", $data)

proc loadData() =
  if not fileExists("save.json"):
    saveData()

  let data = parseJson(readFile("save.json"))
  systemDir = data["systemDir"].getStr()

# Functions

proc addFont() =
  let fontsDir = arg1
  if systemDir == "":
    echo "No system's font directory found"
    echo "please run fontman add-font-dir <system font directory>"
    echo "to add a font directory to import"
    return

  if fileExists(fontsDir):
    echo "Error: Directory expected, received file"
    return

  if not dirExists(fontsDir):
    echo "Directory doesn't exists."
    return

  copyDirWithPermissions(fontsDir, systemDir)

proc delFont() =
  let fontFamily = arg1
  if systemDir == "":
    echo "No system's font directory found"
    echo "please run fontman add-font-dir <system font directory>"
    echo "to add a font directory to import"
    return

  if not dirExists(systemDir):
    echo "Directory doesn't exists"
    return

  for kind, path in walkDir(systemDir):
    if kind == pcDir and path.startsWith(fontFamily):
      echo fmt"File removed: {path}"
      removeDir(path)

proc showFonts() =
  if systemDir == "":
    echo "No system's font directory found"
    echo "please run fontman add-font-dir <system font directory>"
    echo "to add a font directory to import"
    return

  for kind, path in walkDir(systemDir):
    if kind == pcDir:
      echo path

proc addFontDir() =
  let fontsDir = arg1
  if not dirExists(fontsDir):
    echo "No such directory"
    return

  systemDir = arg1
  saveData()

proc delFontDir() =
  systemDir = ""
  saveData()

proc help() = 
  let helpText = readFile("help.txt")
  echo helpText

# Implementation

loadData()

let modes = {
  "add-font": addFont,
  "del-font": delFont,
  "add-font-dir": addFontDir,
  "del-font-dir": delFontDir,
  "show-fonts": showFonts,
  "help": help,
  "": help
}.toTable

if mode in modes:
  modes[mode]()

elif mode == "":
  echo fmt"No arguments found"

else:
  echo fmt"No function found: {mode}"


