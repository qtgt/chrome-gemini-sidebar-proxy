# chrome-gemini-sidebar-proxy

A PAC file and a few helper scripts that put Chrome's Google traffic behind a local proxy and make the Gemini sidebar show up. For the Gemini desktop app's own proxy, see [asar-proxy-inject](https://github.com/qtgt/asar-proxy-inject).

## Files

- `gemini-sidebar.pac` — Google domains go to `PROXY 127.0.0.1:8080`, everything else is `DIRECT`.
- `chrome-gemini-pac.ps1` — turns the PAC file into a `data:` URL and writes it into Chrome's `ProxyMode` / `ProxyPacUrl` policy (HKCU by default, `-Scope HKLM` for all users). `-Proxy` swaps the address, `-Launch` starts Chrome once with `--proxy-pac-url` without touching the registry, `-Remove` deletes just those two values.
- `fix-chrome-gemini.ps1` — stops Chrome, sets `variations_country` and `variations_permanent_consistency_country` to `us` and `is_glic_eligible` to `true` in `Local State`, then marks the file read-only. `-Restore` puts the backup back.
- `chrome-promotions-off.reg` — sets `PromotionsEnabled=0` under `HKLM\SOFTWARE\Policies\Google\Chrome`.

## Usage

```powershell
# policy for the current user, proxy from the PAC file
.\chrome-gemini-pac.ps1

# another proxy address, machine-wide (elevated prompt)
.\chrome-gemini-pac.ps1 -Proxy 127.0.0.1:7890 -Scope HKLM

# one-off launch, no registry change
.\chrome-gemini-pac.ps1 -Launch

# remove the proxy policy again
.\chrome-gemini-pac.ps1 -Remove

# the Local State flags
.\fix-chrome-gemini.ps1
.\fix-chrome-gemini.ps1 -Restore
```

## Notes

- Restart Chrome after changing the policy; it is read at startup.
- `-Remove` only deletes `ProxyMode` and `ProxyPacUrl`; other Chrome policies stay.
- The first run of `fix-chrome-gemini.ps1` keeps `Local State.bak`; later runs do not overwrite it.
- `-Scope HKLM` and the `.reg` file need an elevated prompt.
