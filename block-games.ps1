# block-games.ps1
# Blocks League of Legends / Escape from Tarkov / Steam on this Windows PC.
#  1) Adds domains to the hosts file (0.0.0.0 = unreachable)
#  2) Adds Windows Firewall outbound BLOCK rules for the game programs
# Run from an ADMIN PowerShell:
#   powershell -ExecutionPolicy Bypass -File .\block-games.ps1

#Requires -RunAsAdministrator

$hostsPath = "$env:SystemRoot\System32\drivers\etc\hosts"
$marker    = "# === GAME BLOCK (self-imposed) ==="

$domains = @(
  # --- Riot / League of Legends ---
  "riotgames.com", "www.riotgames.com", "auth.riotgames.com",
  "authenticate.riotgames.com", "account.riotgames.com",
  "clientconfig.rpg.riotgames.com", "entitlements.auth.riotgames.com",
  "status.riotgames.com", "support.riotgames.com",
  "leagueoflegends.com", "www.leagueoflegends.com",
  "riotcdn.net", "lol.secure.dyn.riotcdn.net", "lol.dyn.riotcdn.net",
  "riot-client.secure.dyn.riotcdn.net", "riot-client.dyn.riotcdn.net",
  "riot-geo.pas.si.riotgames.com", "pvp.net",

  # --- Battlestate / Escape from Tarkov ---
  "escapefromtarkov.com", "www.escapefromtarkov.com",
  "launcher.escapefromtarkov.com", "prod.escapefromtarkov.com",
  "battlestategames.com", "www.battlestategames.com",

  # --- Steam ---
  "steampowered.com", "store.steampowered.com", "api.steampowered.com",
  "login.steampowered.com", "help.steampowered.com",
  "partner.steamgames.com", "steamcommunity.com", "www.steamcommunity.com",
  "cdn.akamai.steamstatic.com", "cdn.cloudflare.steamstatic.com",
  "store.akamai.steamstatic.com", "community.akamai.steamstatic.com",
  "clientconfig.akamai.steamstatic.com", "shared.akamai.steamstatic.com",
  "steamcdn-a.akamaihd.net", "steamstore-a.akamaihd.net",
  "steamuserimages-a.akamaihd.net", "media.steampowered.com",
  "steam-chat.com", "s.team"
)

# ---------- 1) hosts ----------
$backup = "$hostsPath.bak_" + (Get-Date -Format "yyyyMMdd_HHmmss")
Copy-Item $hostsPath $backup
Write-Host "hosts backup: $backup"

$current = Get-Content $hostsPath -ErrorAction SilentlyContinue
$lines = @()
if ($current -notcontains $marker) { $lines += ""; $lines += $marker }
foreach ($d in $domains) {
  foreach ($ip in @("0.0.0.0", "::")) {
    $entry = "$ip $d"
    if ($current -notcontains $entry) { $lines += $entry }
  }
}
if ($lines.Count -gt 0) {
  Add-Content -Path $hostsPath -Value $lines -Encoding ASCII
}
ipconfig /flushdns | Out-Null
Write-Host "hosts: added $($lines.Count) lines"

# ---------- 2) Firewall (block the programs themselves) ----------
$programs = @(
  "C:\Riot Games\Riot Client\RiotClientServices.exe",
  "C:\Riot Games\Riot Client\RiotClientUx.exe",
  "C:\Riot Games\League of Legends\LeagueClient.exe",
  "C:\Riot Games\League of Legends\LeagueClientUx.exe",
  "C:\Riot Games\League of Legends\Game\League of Legends.exe",
  "C:\Battlestate Games\BsgLauncher\BsgLauncher.exe",
  "C:\Battlestate Games\EFT\EscapeFromTarkov.exe",
  "C:\Battlestate Games\Escape from Tarkov\EscapeFromTarkov.exe",
  "C:\Program Files (x86)\Steam\steam.exe",
  "C:\Program Files (x86)\Steam\bin\cef\cef.win7x64\steamwebhelper.exe",
  "C:\Program Files (x86)\Steam\bin\cef\cef.win64\steamwebhelper.exe",
  "C:\Program Files\Steam\steam.exe"
)

foreach ($p in $programs) {
  if (Test-Path $p) {
    $name = "GameBlock - " + (Split-Path $p -Leaf)
    if (-not (Get-NetFirewallRule -DisplayName $name -ErrorAction SilentlyContinue)) {
      New-NetFirewallRule -DisplayName $name -Direction Outbound `
        -Program $p -Action Block -Profile Any | Out-Null
      Write-Host "firewall: blocked $p"
    }
  }
}

Write-Host ""
Write-Host "Done. Restart the PC to be sure everything is cut off."
