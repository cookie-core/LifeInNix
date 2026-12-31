# Life in Nix
Tbh this is just a fun project I made while trying to learn nix.

Files in this project:
- `README.md` - this file
- `main.nix` - main file that contains the code
- `field` - file with the grid (`.` is a dead/black cell, `#` is a live/white cell). The height and width of the grid must match the ones specified in the code.

To run it, use this command: `nix eval --file main.nix --raw` (you need Nix installed on your system). And idk if it works on Windows.
