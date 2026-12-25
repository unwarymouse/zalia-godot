// Dump the sprite RESOURCE ORDER (index -> name) from data.win.
// The decompiled GML references sprites by these indices (BODY_SPR = 545 etc.);
// extract_all.csx sorted sprites.json alphabetically, losing the order.
// Run: UndertaleModCli.exe load game/data.win --scripts scripts/dump_sprites_order.csx
// (no ScriptMessage: it can hang the CLI -- see notes/PROGRESS.md)
using System;
using System.IO;
using System.Linq;
using System.Text;
using UndertaleModLib;
using UndertaleModLib.Models;

EnsureDataLoaded();

var sb = new StringBuilder();
for (int i = 0; i < Data.Sprites.Count; i++)
    sb.Append(i).Append('\t').Append(Data.Sprites[i]?.Name?.Content ?? "").Append('\n');
File.WriteAllText(@"Q:\claude_code\z2-gm-port\extracted\meta\sprites_order.txt", sb.ToString());
