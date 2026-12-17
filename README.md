# PhalkLibrary

PhalkLibrary makes Steam treat every non-Steam shortcut like a native game in the library designed to be simple: **install it and start using it with little to no manual setup.** 

The addon supplies the data, and Steam renders it. **EVERYTHING  (almost) IS RENDERED BY STEAM ITSELF. PhalkLibrary only supplies the data steam shows. So, no custom buggy interface styles that hook on steam's css and break every time steam is updated.**.

- **Achievements and playtime:** See playtime and achievement progress from local files, GOG, and RetroAchievements for non-Steam games. Steam can also show a notification when you unlock a local achievement.
- **Game details:** Link a shortcut to its Steam counterpart or import information from IGDB. You can update the link and edit game details from the game's properties.
- **Community content:** Browse community posts for Steam-linked games, or see screenshots, artwork, and trailers from IGDB for games outside Steam.
- **Game music:** Hear music for the game you're browsing in Big Picture, after Steam's startup animation. Preview the saved track or replace it with a YouTube link or search from the game's properties.

## How it works

- **Local achievements:** Reads supported achievement definitions and progress files in the game folder or known emulator locations. Automatic detection depends on compatible files being present; unsupported layouts can be configured manually. Steam notifications are available for newly unlocked local achievements while the game is running.
- **GOG achievements:** Reads the installed GOG Galaxy client's local `galaxy-2.0.db` database in read-only mode. GOG Galaxy must be installed and signed in, and the database must contain exactly one user so progress is attributed safely. No GOG API key is needed.
- **RetroAchievements:** Configure the RetroAchievements username and Web API key in PhalkLibrary settings; matching the game and fetching progress requires network access.
- **Manual achievements:** When no local, GOG, or RetroAchievements set is found, a linked Steam game can supply a cached achievement list. The `PhalkLibrary - Manual Achievements` game properties page lets you set each cached achievement as locked or unlocked and choose its unlock time.
- **Steam data:** PhalkLibrary reads saved playtime from Steam. For achievement icons, a linked Steam game may supply matching icons to other supported sources when names or IDs match.
- **Game details:** The addon looks for a matching Steam game or an IGDB entry. It uses the linked game's details and applies any edits you save in the PhalkLibrary tab of the game's properties.
- **Community content:** Steam-linked shortcuts use the linked game's community feed. For IGDB links, the addon supplies screenshots, artwork, and trailers to Steam's community section.
- **Game music:** PhalkLibrary follows the game you're browsing in Big Picture and plays its saved track. It uses yt-dlp to download tracks from a YouTube link or search, then saves them for later playback. When FFmpeg is available, it is used to process the audio (trim/normalize).
- **Quality of Life:** PhalkLibrary adds several other small QoL stuff, like a Sign out of Windows option to the Big Picture power menu, so you can end your Windows session from Steam.

## Installation

1. Download and install [Millennium](https://docs.steambrew.app/users/getting-started/installation) for Steam.
2. Download the latest PhalkLibrary release from the **Releases** section of this GitHub repository.
3. Close Steam and extract the release archive into `Steam\millennium\plugins\PhalkLibrary` (usually `C:\Program Files (x86)\Steam\millennium\plugins\PhalkLibrary` on Windows). Make sure `plugin.json` is directly inside that folder.
4. Open Steam, go to **Steam → Millennium → Plugins**, and enable **PhalkLibrary**. Restart Steam if prompted.

That's it! Add your non-Steam games to your library and let PhalkLibrary do the rest.

PhalkLibrary stores its settings and data in `Steam/millennium/config/PhalkLibrary`. If its `.env` file is missing, PhalkLibrary downloads its Twitch application credentials automatically. You can replace them in that file if needed.

## Acknowledgements

Special thanks to [gunCannoli](https://github.com/gunCannoli), the creator of [Steam Cartridges](https://github.com/gunCannoli/steam-cartridges), which was a major source of inspiration for PhalkLibrary. I created this addon because I wanted a more automated experience with even deeper integration into Steam's native library, requiring as little manual setup as possible.

If you're looking for a more comprehensive customization experience with greater control over your library, please give Steam Cartridges a try!
