# norfix-batch

Windows Batch SDK for the NORFIX licensing API (`/api/client/*`). No
dependencies — `curl.exe` ships with Windows 10+.

## Layout

- `norfix-demo.bat` — the whole SDK + console menu demo in one file

## Run the demo

1. Edit `norfix-demo.bat`: set `BASE_URL`, `APP_NAME`, `OWNER_ID`, `SECRET`.
2. Double-click or run `norfix-demo.bat` in `cmd`.
3. `1) Handshake`, then `2) License login` (or `4` + `3`), then `5) Session check`.

## Notes

Batch cannot parse JSON. The demo prints the raw server response plus the HTTP
status (`[HTTP 200]`); a real integration greps for `"success":true` or moves
the HTTP call into a helper script. HWID is sent as a stable string and hashed
server-side.
