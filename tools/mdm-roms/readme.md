This directory should only contain mdm patched/build roms (that can
be run from a cart directly) and rom lists.

A romlist is a text file containing a list of rom filenames including a
(relative)path if the romlist file and roms are not in the same folder.

example directory structure:

+-ROMS  
| +-game.bin  
+-mdm-roms  
  +-romlist.txt  

For example if you have the above directory structure where the game roms
are in th ROMS folder and the romlists are in the mdm-roms folder then the
romlist.txt would contain the following line to point to the rom game.bin

..\ROMS\game.bin

mdm roms that are created from a rom list are stored in the same directory
as the romlist file.
