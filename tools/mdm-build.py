################################################################################
print ("MDM rom builder v1.01 by Mr.Blinky Dec 2026\n")
################################################################################

import sys
import os
import hashlib

PATCH_DIR = 'mdm-patches'   #relative path of patch files
MAX_TITLES = 211            #max game titles supported by menu

symbol = {}
romset = bytearray()
rom = bytearray()
titletable = []
romsizetable = []
firstTitleBank = 0
menubase = -1

def usage():
  print('USAGE:\n')
  print(os.path.basename(sys.argv[0])+' romlist. [-nolock][-flash]\n')
  print("Build MDM cart rom using the supplied romlist file.")
  print("Use -nolock for roms > 512K and flashcarts > 256K")
  print("Use -flash for roms written to flashcarts")
  sys.exit()

def fixPath(filename):
  if os.sep == "\\":
    filename = filename.replace("/","\\")
  else:
    filename = filename.replace("\\","/")
  if not os.path.isabs(filename):
    filename = path + filename
  return filename

def loadSymbols(filename):
  try:
    f = open(filename,"r")
    lines = f.readlines()
    f.close()
  except:
    print("Menu requires dasm symbol file "+filename)
    sys.exit()
  for line in lines:
    if line[0] == '-': continue
    i = line.find(' ')
    if i >= 0 :
      sym = line[:i]
      val = int(line [i:].strip()[:4],16)
      symbol[sym] = val & 0x0FFF

def menuVal(s):
    return symbol[s]

def menuAddr(s):
    return menubase + symbol[s]
    
    
def menuChar(c):
    if (c >= '0' and c <= '9') or (c >='A' and c <= 'Z'):
      r =  menuAddr('Ch'+c)
    elif c == "'" or c == '`':
      r = menuAddr('CSQ')    
    elif c == ".":
      r = menuAddr('CDt')    
    elif c == "!":
      r = menuAddr('CEx')    
    elif c == "-":
      r = menuAddr('CMn')    
    elif c == "_":
      r = menuAddr('CDD')    
    elif c == "*":
      r = menuAddr('CAs')    
    elif c == "(" or c == '[':
      r = menuAddr('COP')    
    elif c == ")" or c == ']':
      r = menuAddr('CCP')    
    else:
      r = menuAddr('Spc') #spaces for all remaining chars
    return r & 0xFF
    
def patchFile(file,startbank):
    global rom
    f = open(PATCH_DIR + '/' + file)
    lines=f.read().splitlines()
    f.close()
    
    romtype = ''
    banksize = 4096
    for line in lines:
      line = line.upper().split('MD5:')
      if len(line) == 2:
        found = rom_md5 == line[1].lower().strip()
        if found:
          break
    if found:
      print('Found patch in ' + file)
      sys.stdout.write('Applying patch...')
      for line in lines:
        line = line.split(';')[0].strip() #remove remarks from line
        if line[2:3] == ':':
          addr=int(line[0:2],16) * banksize + (int(line[3:7],16) % banksize)
          addrOverflow = False
          for val in line.split('>')[1].split():
            if val[0] == '+' :
              if addrOverflow:
                rom[addr] = int(val,16) + 1 # in case base addres < 0x0800 is used
                addrOverflow = False
              else:
                bank = startbank + int(val,16)
                rom[addr] = bank & 0xFF
                addrOverflow = bank > 0xFF
            else:
              rom[addr] = int(val,16)
              addrOverflow = False
            addr += 1
        elif "ROMTYPE=3F" in line.upper():
          romtype = "3F"
          banksize = 2048
      if romtype == "3F": #expand tigervision rom
        lastbank = (len(rom)+2047) // 2048 - 1
        newrom = bytearray()
        for bank in range (lastbank):
          newrom += rom[bank * banksize : (bank+1) * banksize] + rom[lastbank * banksize : (lastbank+1) * banksize]
        rom = newrom
      return True
    return False

################################################################################

if len(sys.argv) < 2: usage()
filename  = os.path.abspath(sys.argv[1])
path = os.path.dirname(filename)+os.sep
f = open(filename,"r")
romlist = f.read().splitlines()
f.close()

NoLock = False
Flash = False
for arg in sys.argv:
  if arg.lower() == '-nolock': NoLock = True
  if arg.lower() == '-flash': Flash = True
  
for romfile in romlist:
  if len (romfile.strip()) > 0 and romfile[0] != '#':
    title = "GAMETITLE_{:03}".format(len(romsizetable)+1)
    i = romfile.find(';')
    if i > 0: title = romfile[:i].upper()
    if i >= 0: romfile = romfile[i+1:]
    f = open(fixPath(romfile), 'rb')
    rom = bytearray(f.read())
    f.close()
    if title == 'SAFETYNET':
      firstTitleBank += 1
    elif title == 'MENU':
      menubase = firstTitleBank * 0x1000
      firstTitleBank += 1
      loadSymbols(fixPath(os.path.splitext(romfile)[0]+'.sym'))
    else:
      titletable.append(title)
      rom_md5 = hashlib.md5(rom).hexdigest()
      patched = False
      if os.path.exists(PATCH_DIR):
        for file in os.listdir(PATCH_DIR):
          if file.endswith('.mdm'):
            if patchFile(file,len(romset) // 0x1000):
              patched = True
              break
      if patched:
        print('Adding patched rom ' + romfile)
      else:
        print('Adding unmodified rom ' + romfile)
      if len(rom) == 0x800:
        rom = rom + rom #expand 2K rom to 4K rom
      elif len(rom) > 0x10000:
        print ("rom {} is too large. roms larger than 64K are not supported.")
        sys.exit()
      if len(romsizetable) == MAX_TITLES:
        print("Romlist contains too many roms. Max of {} roms are allowed.".format(MAX_TITLES))
        sys.exit()
      romsizetable.append(len(rom) // 0x1000 - 1)
    romset += rom
    
if menubase >= 0:
  print("Patching menu rom...")
  # add title names to menu
  p = menuAddr('TitleStrings')
  for title in titletable:
    if len(title) > 13: title = title[:12].strip() + '_' #shorten long titles
    if len(title)< 13: title += " " * (13 - len(title)) # pad short titles
    for c in title:
      romset[p] = menuChar(c)
      p += 1
  # add rom sizes to menu
  NrTitles = len(romsizetable)
  p = menuAddr('RomSizeTable')
  for i in range(NrTitles):
    if (i & 1) == 0:
      romset[p] = romsizetable[i]
    else:
      romset[p] = romset[p] | (romsizetable[i] << 4)
      p += 1
  #set number of menu titles
  romset[menuAddr('PatchTitles1')] = NrTitles  
  romset[menuAddr('PatchTitles2')] = NrTitles  
  romset[menuAddr('PatchTitles3')] = NrTitles
  romset[menuAddr('PatchLastTitle1')] = NrTitles - 1
  romset[menuAddr('PatchLastTitle2')] = NrTitles - 1
  NrLines = menuVal('NrLines')
  LastPageTopTitle = (NrTitles-1) // NrLines * NrLines
  LastPageTitle = LastPageTopTitle + NrLines
  romset[menuAddr('PatchLastPageTitle1')] = LastPageTitle
  romset[menuAddr('PatchLastPageTitle2')] = LastPageTitle
  romset[menuAddr('PatchLastLine')] = (NrTitles-1) % NrLines
  
  LastPage = menuVal('TitleStrings') + LastPageTopTitle * menuVal('TitleLen')
  romset[menuAddr('PatchLastPageLSB')] = LastPage & 0xFF
  romset[menuAddr('PatchLastPageMSB')] = LastPage >> 8 | 0xF0
  #for flashchip
  if Flash: romset[menuAddr('PatchBankFix')] = 0x40
  else: romset[menuAddr('PatchBankFix')] = 0
  #for bankswitch locking
  if NoLock: romset[menuAddr('PatchLock')] = 0
  else: romset[menuAddr('PatchLock')] = 0x80
  
  romset[menuAddr('PatchStartBank')] = firstTitleBank 
if len(romset) != 0:    
  filename = os.path.splitext(filename)[0]+'-mdm.bin'        
  f = open(filename,'wb')
  f.write(romset)
  f.close()
  print('\nSaved {}K mdm rom to {}'.format(len(romset) // 1024,filename))

