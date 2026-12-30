# WhisperPal (Pokec)

![WhisperPal (Pokec)](images/banner.jpeg)

**Whispers as real conversations.** WhisperPal is a whisper messenger for World of Warcraft: your private messages and Battle.net whispers become real chats, with a conversation list, full history, message previews and a handy bubble – as a chat tab or a floating window.

In Czech the addon is called **Pokec**, and so is its folder.

## Download & install

### CurseForge (automatic updates)
Install **WhisperPal (Pokec)** in the CurseForge app, or download it on [CurseForge](https://www.curseforge.com/wow/addons/pokec).

### Installer – Windows, macOS, Linux
One file for all systems: it finds your World of Warcraft folder, downloads the newest WhisperPal from this page and puts it into `_forever_/Interface/AddOns`. Run it again to update. Your settings and conversations stay.

**Windows**
1. Download [install-pokec.cmd](https://github.com/Tami68/Pokec-download/releases/latest/download/install-pokec.cmd).
2. Double-click it. If Windows says *"Windows protected your PC"*, click **More info → Run anyway**.

**macOS / Linux** – open Terminal and paste:
```
curl -fsSL https://raw.githubusercontent.com/Tami68/Pokec-download/main/install-pokec.cmd | bash
```

If the installer cannot find the game, it asks for the folder: paste it (or drag it into the window), or press Enter and pick it.

### Manual
1. Download `Pokec-x.y.z.zip` from [Releases](https://github.com/Tami68/Pokec-download/releases/latest).
2. Unzip it and move the **Pokec** folder into `Interface/AddOns` inside the `_forever_` folder of your game:
   - Windows: `C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns`
   - macOS: `/Applications/World of Warcraft/_forever_/Interface/AddOns`
   - Linux (Wine / Lutris): `<wine prefix>/drive_c/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns`
3. Restart the game and type `/wp`.

## Features

### 💬 Conversations
- Every whisper partner gets **their own conversation with full history** (kept between sessions).
- **Friends on all your characters**: one shared conversation, your messages from another character show its name. Whispers with other players stay with the character that had them.
- Conversation list with **unread badges**, **online status** and **class colors**.
- The online dot goes out as soon as a friend or Battle.net friend **goes offline**.
- Start a chat with friends, guild members, your group or anyone by name.
- Right-click a conversation: **invite to party, add as a friend, pin to top, mute, hide or delete**.
- The header shows **level, class and last known zone**, and whether the other player uses WhisperPal too.
- **Battle.net whispers** supported, also from the character your Battle.net friend plays: all in one conversation. A message to an offline Battle.net friend waits and is sent when they come online.
- **Text colours:** their text pink (like game whispers), yours white – change both in the settings or give one person their own colour (right-click a conversation).

### 🪟 Chat tab or floating window
- Use WhisperPal as a **tab inside your chat** (next to General) or as a **floating window** you can move anywhere.
- **Minimize** the window into a small **bubble** with an envelope icon – drag it wherever you like.
- **Collapse the top bar** of a conversation so only the name stays (remembered).
- **In a fight** WhisperPal lets go of the keyboard at once, so your skills work; the floating window shrinks to the bubble or fades out and comes back after the fight.

### 🔔 Message previews
- A new message shows a short **preview next to the bubble** – the window does not pop up and interrupt you.
- **Click the preview** to open the conversation and reply right away.
- **Choose the message sound** from short beeps and clicks (default = the classic whisper sound); the preview never overlaps.

### ⚡ Fits your habits
- **Whisper from the player menu** (right-click a player → Whisper), or reply the way you always do, and the conversation opens in WhisperPal – the existing one if you already talked.
- Link an item from your bags or a **quest** (quest log or tracker) the usual way to send it as a clickable link.
- **Leave the line after sending** (setting, on by default): Enter sends and the keys go back to the game at once; off, you stay in the line and keep writing.
- **Leave the line in combat** (setting, on by default): a fight takes the keyboard back for your skills; off, you keep typing until Esc or Enter.
- **Text size** (setting): make the messages and the input line bigger or smaller.
- An unfinished message stays in the input line until you send it. In the floating window one **Esc** shrinks it to the bubble; **Esc** also closes the settings.
- **Your own key** for WhisperPal (set it in the settings, none by default): press it to open, again to close; in a chat tab it switches to WhisperPal and back. With a player of your faction targeted it opens your conversation with them.
- **Minimap button** that works with minimap button bars; **ElvUI / Titan Panel** can show your unread count.
- **Three looks:** Classic Blizzard, Simple modern or Messenger (rounded window, its own font) – each addon has its own setting.
- **Settings** also in **Options → AddOns**, with help on hover for every option.
- **English and Czech** interface (English by default).

## Commands
Use `/wp`, `/whisperpal` or `/pokec`, all work the same.

| Command | What it does |
|---|---|
| `/wp` | open / close WhisperPal |
| `/wp <name>` | open a conversation with a player |
| `/wp config` | settings |
| `/wp minimap` | show / hide the minimap button |
| `/wp diag` | chat tab state (for bug reports) |
| `/wp about` | about, feedback and support |
| `/wp help` | all commands |

**Bundled libraries:** LibStub, CallbackHandler, LibDataBroker, LibDBIcon, LibSharedMedia – nothing else to install.

## Feedback & bug reports
Found a bug or have an idea? Write to **addon.maker.feedback@gmail.com** or leave a comment on CurseForge.

---
**Do you like my work?** [Buy me a Ko-fi ♥](https://ko-fi.com/X8U72CHIDE) – thank you very much!
