// Headless full extraction of a GM:S 1.4 data.win for the Godot port.
// Run: UndertaleModCli.exe load <data.win> --scripts extract_all.csx
using System;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;
using System.Collections.Generic;
using System.Collections.Concurrent;
using UndertaleModLib;
using UndertaleModLib.Models;
using UndertaleModLib.Util;

EnsureDataLoaded();

const string OUT = @"Q:\claude_code\z2-gm-port\extracted";
JsonSerializerOptions JOPTS = new() { WriteIndented = true };

void Log(string s) => ScriptMessage(s);
string J(params string[] parts) => Path.Combine(new[] { OUT }.Concat(parts).ToArray());
void EnsureDir(string p) => Directory.CreateDirectory(p);

foreach (var d in new[] { "code", "sprites", "sounds", "fonts", "tilesets", "rooms", "meta" })
    EnsureDir(J(d));

// ---------------------------------------------------------------- general info
try
{
    var gi = Data.GeneralInfo;
    List<string> roomOrder = new();
    try { foreach (var r in gi.RoomOrder) roomOrder.Add(r.Resource?.Name?.Content ?? "<null>"); }
    catch (Exception e) { roomOrder.Add("ERROR: " + e.Message); }
    var info = new
    {
        FileName = gi.FileName?.Content,
        Name = gi.Name?.Content,
        DisplayName = gi.DisplayName?.Content,
        GameID = gi.GameID,
        Version = $"{gi.Major}.{gi.Minor}.{gi.Release}.{gi.Build}",
        DefaultWindow = new { W = gi.DefaultWindowWidth, H = gi.DefaultWindowHeight },
        IsYYC = Data.IsYYC(),
        Counts = new
        {
            Sprites = Data.Sprites?.Count ?? 0,
            Backgrounds = Data.Backgrounds?.Count ?? 0,
            Sounds = Data.Sounds?.Count ?? 0,
            Objects = Data.GameObjects?.Count ?? 0,
            Scripts = Data.Scripts?.Count ?? 0,
            Rooms = Data.Rooms?.Count ?? 0,
            Code = Data.Code?.Count ?? 0,
            Fonts = Data.Fonts?.Count ?? 0,
            Shaders = Data.Shaders?.Count ?? 0,
            Extensions = Data.Extensions?.Count ?? 0,
            TexturePages = Data.EmbeddedTextures?.Count ?? 0,
        },
        RoomOrder = roomOrder,
    };
    File.WriteAllText(J("meta", "general_info.json"), JsonSerializer.Serialize(info, JOPTS));
    Log("general_info.json written");
}
catch (Exception e) { Log("GEN8 EXPORT FAILED: " + e); }

// ---------------------------------------------------------------- extensions
try
{
    var exts = Data.Extensions.Select(x => new
    {
        Name = x.Name?.Content,
        ClassName = x.ClassName?.Content,
        Files = x.Files.Select(f => new
        {
            FileName = f.Filename?.Content,
            Kind = f.Kind.ToString(),
            InitScript = f.InitScript?.Content,
            Functions = f.Functions.Select(fn => fn.Name?.Content).ToList(),
        }).ToList(),
    }).ToList();
    File.WriteAllText(J("meta", "extensions.json"), JsonSerializer.Serialize(exts, JOPTS));
    Log($"extensions.json written ({exts.Count})");
}
catch (Exception e) { Log("EXTN EXPORT FAILED: " + e); }

// ---------------------------------------------------------------- scripts index
try
{
    var scripts = Data.Scripts.Select(s => new
    {
        Name = s.Name?.Content,
        Code = s.Code?.Name?.Content,
    }).ToList();
    File.WriteAllText(J("meta", "scripts_index.json"), JsonSerializer.Serialize(scripts, JOPTS));
    Log($"scripts_index.json written ({scripts.Count})");
}
catch (Exception e) { Log("SCPT EXPORT FAILED: " + e); }

// ---------------------------------------------------------------- objects
try
{
    var objs = new List<object>();
    foreach (var o in Data.GameObjects)
    {
        var events = new List<object>();
        for (int t = 0; t < o.Events.Count; t++)
        {
            foreach (var ev in o.Events[t])
            {
                events.Add(new
                {
                    Type = t,
                    TypeName = ((EventType)t).ToString(),
                    Subtype = ev.EventSubtype,
                    Code = ev.Actions.Select(a => a.CodeId?.Name?.Content).Where(n => n != null).ToList(),
                });
            }
        }
        objs.Add(new
        {
            Name = o.Name?.Content,
            Sprite = o.Sprite?.Name?.Content,
            Mask = o.TextureMaskId?.Name?.Content,
            Parent = o.ParentId?.Name?.Content,
            Depth = o.Depth,
            Visible = o.Visible,
            Solid = o.Solid,
            Persistent = o.Persistent,
            UsesPhysics = o.UsesPhysics,
            Events = events,
        });
    }
    File.WriteAllText(J("meta", "objects.json"), JsonSerializer.Serialize(objs, JOPTS));
    Log($"objects.json written ({objs.Count})");
}
catch (Exception e) { Log("OBJT EXPORT FAILED: " + e); }

// ---------------------------------------------------------------- rooms
try
{
    var rooms = new List<object>();
    foreach (var r in Data.Rooms)
    {
        rooms.Add(new
        {
            Name = r.Name?.Content,
            Caption = r.Caption?.Content,
            Width = r.Width,
            Height = r.Height,
            Speed = r.Speed,
            Persistent = r.Persistent,
            BackgroundColor = r.BackgroundColor,
            DrawBackgroundColor = r.DrawBackgroundColor,
            CreationCode = r.CreationCodeId?.Name?.Content,
            Flags = r.Flags.ToString(),
            Backgrounds = r.Backgrounds.Where(b => b.Enabled).Select(b => new
            {
                b.Foreground,
                Background = b.BackgroundDefinition?.Name?.Content,
                b.X, b.Y, b.TiledHorizontally, b.TiledVertically, b.SpeedX, b.SpeedY, b.Stretch,
            }).ToList(),
            Views = r.Views.Where(v => v.Enabled).Select(v => new
            {
                v.ViewX, v.ViewY, v.ViewWidth, v.ViewHeight,
                v.PortX, v.PortY, v.PortWidth, v.PortHeight,
                v.BorderX, v.BorderY, v.SpeedX, v.SpeedY,
                Follow = v.ObjectId?.Name?.Content,
            }).ToList(),
            Instances = r.GameObjects.Select(g => new
            {
                Object = g.ObjectDefinition?.Name?.Content,
                g.X, g.Y, g.InstanceID, g.ScaleX, g.ScaleY, g.Rotation, g.Color,
                CreationCode = g.CreationCode?.Name?.Content,
            }).ToList(),
            Tiles = r.Tiles.Select(t => new
            {
                Background = t.BackgroundDefinition?.Name?.Content,
                t.X, t.Y, t.SourceX, t.SourceY, t.Width, t.Height, t.TileDepth,
                t.InstanceID, t.ScaleX, t.ScaleY, t.Color,
            }).ToList(),
        });
    }
    File.WriteAllText(J("rooms", "rooms.json"), JsonSerializer.Serialize(rooms, JOPTS));
    Log($"rooms.json written ({rooms.Count})");
}
catch (Exception e) { Log("ROOM EXPORT FAILED: " + e); }

// ---------------------------------------------------------------- sprites (PNG, padded) + metadata
try
{
    var spriteMeta = new ConcurrentBag<(string Name, object Obj)>();
    ConcurrentDictionary<string, ConcurrentBag<(UndertaleTexturePageItem item, string path)>> byPage = new();
    Parallel.ForEach(Data.Sprites, spr =>
    {
        if (spr is null) return;
        spriteMeta.Add((spr.Name?.Content ?? "", new
        {
            Name = spr.Name?.Content,
            Width = spr.Width, Height = spr.Height,
            OriginX = spr.OriginX, OriginY = spr.OriginY,
            MarginLeft = spr.MarginLeft, MarginRight = spr.MarginRight,
            MarginTop = spr.MarginTop, MarginBottom = spr.MarginBottom,
            BBoxMode = spr.BBoxMode, SepMasks = spr.SepMasks.ToString(),
            Transparent = spr.Transparent, Smooth = spr.Smooth,
            Frames = spr.Textures?.Count ?? 0,
        }));
        if (spr is not { SSpriteType: UndertaleSprite.SpriteType.Normal, Textures.Count: > 0 }) return;
        string dir = J("sprites", spr.Name.Content);
        EnsureDir(dir);
        for (int i = 0; i < spr.Textures.Count; i++)
        {
            if (spr.Textures[i]?.Texture is null) continue;
            var item = spr.Textures[i].Texture;
            var bag = byPage.GetOrAdd(item.TexturePage.Name.Content, _ => new());
            bag.Add((item, Path.Combine(dir, $"{spr.Name.Content}_{i}.png")));
        }
    });
    File.WriteAllText(J("meta", "sprites.json"), JsonSerializer.Serialize(spriteMeta.OrderBy(s => s.Name).Select(s => s.Obj).ToList(), JOPTS));

    int pagesDone = 0;
    Parallel.ForEach(byPage, new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount / 4) }, kvp =>
    {
        using TextureWorker worker = new();
        foreach (var (item, path) in kvp.Value)
            worker.ExportAsPNG(item, path, null, true); // padded = uniform frame size
        System.Threading.Interlocked.Increment(ref pagesDone);
    });
    Log($"sprites exported ({Data.Sprites.Count} sprites, {pagesDone} texture pages)");
}
catch (Exception e) { Log("SPRT EXPORT FAILED: " + e); }

// ---------------------------------------------------------------- backgrounds / tilesets
try
{
    var bgMeta = new List<object>();
    using (TextureWorker worker = new())
    {
        foreach (var bg in Data.Backgrounds)
        {
            if (bg is null) continue;
            bgMeta.Add(new { Name = bg.Name?.Content, Transparent = bg.Transparent, Smooth = bg.Smooth });
            if (bg.Texture is not null)
                worker.ExportAsPNG(bg.Texture, J("tilesets", bg.Name.Content + ".png"));
        }
    }
    File.WriteAllText(J("meta", "backgrounds.json"), JsonSerializer.Serialize(bgMeta, JOPTS));
    Log($"backgrounds exported ({bgMeta.Count})");
}
catch (Exception e) { Log("BGND EXPORT FAILED: " + e); }

// ---------------------------------------------------------------- fonts
try
{
    var fontMeta = new List<object>();
    using (TextureWorker worker = new())
    {
        foreach (var f in Data.Fonts)
        {
            if (f is null) continue;
            fontMeta.Add(new
            {
                Name = f.Name?.Content,
                DisplayName = f.DisplayName?.Content,
                Size = f.EmSize, Bold = f.Bold, Italic = f.Italic,
                RangeStart = f.RangeStart, RangeEnd = f.RangeEnd,
                Glyphs = f.Glyphs.Select(g => new
                {
                    Char = (int)g.Character,
                    g.SourceX, g.SourceY, g.SourceWidth, g.SourceHeight, g.Shift, g.Offset,
                }).ToList(),
            });
            if (f.Texture is not null)
                worker.ExportAsPNG(f.Texture, J("fonts", f.Name.Content + ".png"));
        }
    }
    File.WriteAllText(J("meta", "fonts.json"), JsonSerializer.Serialize(fontMeta, JOPTS));
    Log($"fonts exported ({fontMeta.Count})");
}
catch (Exception e) { Log("FONT EXPORT FAILED: " + e); }

// ---------------------------------------------------------------- shaders
try
{
    var shaders = Data.Shaders.Select(s => new
    {
        Name = s.Name?.Content,
        Type = s.Type.ToString(),
        VertGLSL_ES = s.GLSL_ES_Vertex?.Content,
        FragGLSL_ES = s.GLSL_ES_Fragment?.Content,
    }).ToList();
    File.WriteAllText(J("meta", "shaders.json"), JsonSerializer.Serialize(shaders, JOPTS));
    Log($"shaders.json written ({shaders.Count})");
}
catch (Exception e) { Log("SHDR EXPORT FAILED: " + e); }

// ---------------------------------------------------------------- sounds (incl. audiogroup .dat)
try
{
    byte[] EMPTY_WAV = Convert.FromBase64String("UklGRiQAAABXQVZFZm10IBAAAAABAAIAQB8AAAB9AAAEABAAZGF0YQAAAAA=");
    Dictionary<string, IList<UndertaleEmbeddedAudio>> groups = new();
    IList<UndertaleEmbeddedAudio> GetGroup(UndertaleSound snd)
    {
        string name = snd.AudioGroup?.Name?.Content ?? "audiogroup_default";
        if (groups.TryGetValue(name, out var cached)) return cached;
        string rel = $"audiogroup{snd.GroupID}.dat";
        string path = Path.Combine(Path.GetDirectoryName(FilePath), rel);
        if (!File.Exists(path)) { Log($"  missing {rel}"); groups[name] = null; return null; }
        using var fs = new FileStream(path, FileMode.Open, FileAccess.Read);
        var gdata = UndertaleIO.Read(fs, (w, _) => Log($"  warn loading {name}: {w}"));
        groups[name] = gdata.EmbeddedAudio;
        return gdata.EmbeddedAudio;
    }

    var soundMeta = new List<object>();
    int exported = 0, empty = 0;
    foreach (var snd in Data.Sounds)
    {
        if (snd is null) continue;
        bool comp = snd.Flags.HasFlag(UndertaleSound.AudioEntryFlags.IsCompressed);
        bool emb = snd.Flags.HasFlag(UndertaleSound.AudioEntryFlags.IsEmbedded);
        string ext = (emb && !comp) ? ".wav" : ".ogg";
        byte[] bytes = null;
        if (snd.AudioFile is not null) bytes = snd.AudioFile.Data;
        else if (snd.GroupID > Data.GetBuiltinSoundGroupID())
        {
            var grp = GetGroup(snd);
            if (grp is not null && snd.AudioID >= 0 && snd.AudioID < grp.Count) bytes = grp[snd.AudioID].Data;
        }
        if (bytes is null) { bytes = EMPTY_WAV; ext = ".wav"; empty++; }
        // sniff actual container: OGG files start with "OggS"
        if (bytes.Length > 4 && bytes[0] == 'O' && bytes[1] == 'g' && bytes[2] == 'g') ext = ".ogg";
        else if (bytes.Length > 4 && bytes[0] == 'R' && bytes[1] == 'I' && bytes[2] == 'F') ext = ".wav";
        File.WriteAllBytes(J("sounds", snd.Name.Content + ext), bytes);
        exported++;
        soundMeta.Add(new
        {
            Name = snd.Name?.Content,
            File = snd.Name.Content + ext,
            OrigFile = snd.File?.Content,
            Group = snd.AudioGroup?.Name?.Content,
            GroupID = snd.GroupID,
            Volume = snd.Volume, Pitch = snd.Pitch,
            Flags = snd.Flags.ToString(),
        });
    }
    File.WriteAllText(J("meta", "sounds.json"), JsonSerializer.Serialize(soundMeta, JOPTS));
    Log($"sounds exported ({exported}, {empty} empty)");
}
catch (Exception e) { Log("SOND EXPORT FAILED: " + e); }

// ---------------------------------------------------------------- code (decompiled GML) — last, slowest
try
{
    if (Data.IsYYC()) { Log("YYC — no code!"); }
    else
    {
        GlobalDecompileContext ctx = new(Data);
        var settings = Data.ToolInfo.DecompilerSettings;
        var toDump = Data.Code.Where(c => c.ParentEntry is null).ToList();
        int fails = 0;
        Parallel.ForEach(toDump, code =>
        {
            string path = J("code", code.Name.Content + ".gml");
            try
            {
                File.WriteAllText(path, new Underanalyzer.Decompiler.DecompileContext(ctx, code, settings).DecompileToString());
            }
            catch (Exception e)
            {
                File.WriteAllText(path, "/*\nDECOMPILER FAILED!\n\n" + e + "\n*/");
                System.Threading.Interlocked.Increment(ref fails);
            }
        });
        Log($"code exported ({toDump.Count} entries, {fails} failed)");
    }
}
catch (Exception e) { Log("CODE EXPORT FAILED: " + e); }

Log("=== EXTRACTION COMPLETE ===");
