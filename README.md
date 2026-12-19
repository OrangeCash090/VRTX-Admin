# VRTX Admin
A server-authoritative admin system for Vortex.\
This is a demo, expect bugs.

## Setup
To quickly import this project into your game in Vortex Studio, download the latest .vrtx file from Releases. Then, follow these steps:

1. Move `VRTXAdmin_ClientLoader` into `StarterPlayerScripts`
2. Move `VRTXAdmin_ServerLoader` into `ServerScriptService`
3. Edit `VRTXAdmin/Config` and put your username into the `Users` field of `Config.Levels` like this:

    ```lua
    Config.Levels = {
        { Level = Rank.Owner, Users = {"orangecash"} },
        { Level = Rank.Admin, Users = {} },
    }
    ```

## Reporting Bugs
Please make use of the `Issues` tab in this repository for specific bugs, or ping me in my [forum post](https://discord.com/channels/1496551960294199386/1581822331704316045) in the Vortex Discord.

## Attributions
This project pulls inspiration/uses code from these repositories:
* https://github.com/ocornut/imgui
* https://github.com/ROBLOX/Core-Scripts/blob/master/CoreScriptsRoot/Libraries/RbxUtility.lua
* https://github.com/Epix-Incorporated/Adonis

## Special Thanks
* `@kindtracker` - Fast respawn mechanism.
* `@Waset` - Avatar headshot image method.
* `@Xenix` - vrtx file format docs.