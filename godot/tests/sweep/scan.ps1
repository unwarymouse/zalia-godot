# scan.ps1 -Log <file>: every suspicious line. Known = the engine's exit-leak lines (PORT_HANDOFF D-2).
param([Parameter(Mandatory)][string]$Log)
$pat = 'ERROR','SCRIPT ERROR','Parse Error','Failed to load','Invalid call','Invalid get index','Invalid set index','Null instance','null instance','Previously freed','previously freed',
  'was not declared','Cannot convert','Attempt to call','Condition .* is true','resources still in use','ObjectDB instances','RID allocations.*leaked','^WARNING','^  FAIL','Invalid (access|operands|type)','Out of bounds','Division by zero','Stack overflow'
Select-String -Path $Log -Pattern $pat -CaseSensitive | Where-Object { $_.Line -notmatch '^\s+OK ' } | ForEach-Object {
  [pscustomobject]@{ Line = $_.LineNumber; Text = $_.Line.Trim(); Known = $_.Line -match 'still in use at exit|leaked at exit' } }
