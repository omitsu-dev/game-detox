# game-detox

*Less gaming, more living.*

A small PowerShell script that blocks **League of Legends**, **Escape from Tarkov**, and **Steam** on a Windows PC.

If you keep installing a game, uninstalling it, then installing it again, this script adds friction so you stop going around in that loop. It's for when you've decided to take a break and want your PC to back you up.

## What it does

1. **Edits the hosts file.** It points the game and store domains to `0.0.0.0`, so the client, launcher and store pages can't connect. A backup of your original hosts file is saved first as `hosts.bak_<date>`.
2. **Flushes the DNS cache** so the change takes effect right away.
3. **Adds Windows Firewall rules.** It creates outbound block rules named `GameBlock - <program>` for the game clients and launchers it finds. These keep working even if the server IPs change.

It does **not** delete or uninstall anything.

## Usage

1. Download `block-games.ps1`.
2. Open PowerShell **as Administrator**.
3. Go to the folder you downloaded it to and run:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\block-games.ps1
   ```

4. Restart your PC.

If you installed a game somewhere other than the default location, edit the paths in the `$programs` list in the script.

## Undo

Run these in PowerShell as Administrator:

```powershell
# Remove the firewall rules
Get-NetFirewallRule -DisplayName "GameBlock - *" | Remove-NetFirewallRule

# Restore hosts from the backup (replace the date with your backup's name)
Copy-Item "$env:SystemRoot\System32\drivers\etc\hosts.bak_YYYYMMDD_HHMMSS" `
          "$env:SystemRoot\System32\drivers\etc\hosts" -Force
ipconfig /flushdns
```

## Tips

- Undoing a block you set yourself only takes a few minutes. For it to stick, ask someone you trust to set up parental controls (such as Microsoft Family Safety) and keep the password.
- Uninstalling the games is still the simplest step.
- Have something else ready to do when you'd normally play.

## Notes

- Windows only.
- Game companies change their domains and install paths from time to time. If something gets through, PRs that update the lists are welcome.
- Use at your own risk.

## License

MIT

## Support

If this helped you, you can support the project via [GitHub Sponsors](https://github.com/sponsors/omitsu-dev). Thank you!
