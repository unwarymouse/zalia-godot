using System; using System.IO; using UndertaleModLib; using UndertaleModLib.Models; using UndertaleModLib.Compiler;
EnsureDataLoaded();
string dir = Environment.GetEnvironmentVariable("ORACLE_DIR");
string nm = Environment.GetEnvironmentVariable("ORACLE_NAME");
var g = new CodeImportGroup(Data) { AutoCreateAssets = true };
foreach (var f in Directory.GetFiles(Path.Combine(dir, "gml"), "*.gml")) { g.QueueReplace(Path.GetFileNameWithoutExtension(f), File.ReadAllText(f)); Console.WriteLine("REPLACED " + Path.GetFileNameWithoutExtension(f)); }
g.Import();
Data.GeneralInfo.Name = Data.Strings.MakeString(nm);
Data.GeneralInfo.FileName = Data.Strings.MakeString(nm);
Data.GeneralInfo.DisplayName = Data.Strings.MakeString(nm);
Console.WriteLine("BYTECODE " + Data.GeneralInfo.BytecodeVersion + " rel " + Data.GeneralInfo.Major + "." + Data.GeneralInfo.Minor + "." + Data.GeneralInfo.Release + "." + Data.GeneralInfo.Build);
