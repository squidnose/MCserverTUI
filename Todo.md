# Todo
- [ ] Duplicate MCserver - Unsure if i want to implement (Because it seems like to much bloat)
- [ ] Add log interpreter (View all info on a selected player)
- [ ] Showcase Videos:
  - 1. Motivation ("Selling it")
  - 2. Turn Old PC into MCserver (Vanilla and Tunneling)
  - 3. Java + Bedrock Crossplay MCserver (Fabric, Geyser, Floodgate)
  - 4. Modded MCserver (Forge+Create+Terrain Mods)
  - 5. MCserver Hub (Velocity+ Geyser+Floodgate+Via Version)
- [ ] A memory selection script or document
- [ ] Be able to enter URL for collection ID and deduce the ID from the link
- [ ] Term utils for either mcdir or backups
- [ ] Add .desktop file creator - Unsure if i want to implement (It would only be good for linux/BSD desktop users)
- [ ] Unify manual-downloader and modrinth-downloader
- [ ] separate version choosing
- [ ] More modularity - More use MC-server Lib
- [ ] Separate tmux management from Manage-Servers.sh
  - start/stop mcserver
  - Close session: A) exit, B) crtl+c, C) kill session(Ask user)
- [ ] Add pumkinMC support
- [ ] Add option to set default java version

# Bugs
- [ ] stop command does not work when the server is fabric and eula=false


# To put into library function
- validate memory input (re-write)
- start/stop mcserver (For new-server, mange-server and backups)
- Choose a server menu
- Colors chooser - re-witen to also apply to BackupsRsyncTUI

## TOTAL RE-DESIGHN
- Make the base MCserverTUI aprat of the repo. 
- Make BackupsRsyncTUI and Runneling services a module. 
- File structure:
    - MCserverTUI.sh
    - setup.sh (switch to Use Lbac )
    - scripts (The base scripts)
    - Docs
    - Modules
        - Backups-RSYNC-TUI https://codeberg.org/squidnose-code/Backups-RSYNC-TUI.git
        - Tunneling serveices https://codeberg.org/squidnose-code/Tunneling-Services.git
        - System manager/updater (New Repo)
        - Cronutils Add/remove cronjobs (New Repo)
        - SSH-TUI (New Repo)
    - settings.sh
        - Add updater for MCserverTUI
            - Manage modules update aswell
        - 
