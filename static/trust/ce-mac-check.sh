#!/bin/sh
# Read-only Cyber Essentials v3.3 self-check for a Mac. Changes nothing and
# needs no sudo. Writes a report to stdout; it contains user names and
# listening ports, so keep it private.
#   sh ce-mac-check.sh > ce-evidence.txt 2>&1
echo "== date"; date -u
echo "== os"; sw_vers
echo "== pending updates"; softwareupdate --list
echo "== auto update settings"
for k in AutomaticCheckEnabled AutomaticDownload AutomaticallyInstallMacOSUpdates CriticalUpdateInstall ConfigDataInstall; do
  printf "%s=" "$k"
  defaults read /Library/Preferences/com.apple.SoftwareUpdate "$k" 2>/dev/null || echo unset
done
echo "== filevault"; fdesetup status
echo "== firewall"; /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate --getstealthmode --getblockall
echo "== sip"; csrutil status
echo "== gatekeeper"; spctl --status
echo "== xprotect"; defaults read /Library/Apple/System/Library/CoreServices/XProtect.bundle/Contents/Info.plist CFBundleShortVersionString
echo "== screen lock"; sysadminctl -screenLock status 2>&1
echo "== auto login"; defaults read /Library/Preferences/com.apple.loginwindow autoLoginUser 2>&1
echo "== users uid>=500"; dscl . list /Users UniqueID | awk '$2>=500'
echo "== admin group"; dscl . -read /Groups/admin GroupMembership
echo "== current user groups"; id -Gn
echo "== listening tcp (own processes)"; lsof -nP -iTCP -sTCP:LISTEN
echo "== brew outdated"
if command -v brew >/dev/null; then HOMEBREW_NO_AUTO_UPDATE=1 brew outdated; else echo "no brew"; fi
