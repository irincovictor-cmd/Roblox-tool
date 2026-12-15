package main

import (
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"robloxtool.local/v44/common"
	"robloxtool.local/v44/updates"
	"strings"
	"time"
)

// A release build injects the publisher's Ed25519 public key. An unconfigured
// development build never downloads or executes unsigned updates.
var releasePublicKey string

const currentVersion = "v44.1.0"

func settings(local string) (string, error) {
	dir := filepath.Join(local, "RobloxToolRuntime", "update-settings")
	return dir, common.Dir(dir)
}
func exists(p string) bool { _, e := os.Stat(p); return e == nil }
func notice(s string)      { common.Dialog(s, "Roblox Tool — software updates", 0x40) }
func hashFile(p string) (string, error) {
	f, e := os.Open(p)
	if e != nil {
		return "", e
	}
	defer f.Close()
	h := sha256.New()
	_, e = io.Copy(h, io.LimitReader(f, updates.MaxAsset+1))
	return hex.EncodeToString(h.Sum(nil)), e
}

// The helper uses fixed PowerShell code and explicit environment values only.
// File.Replace swaps the verified file atomically, on the target's own volume.
// A real dashboard Shown event is the post-install health signal.
const helperScript = `$ErrorActionPreference='Stop'; $target=$env:RTU_TARGET; $stage=$env:RTU_STAGE; $backup=$target+'.previous'; $ready=Join-Path $stage 'ready'; $new=Join-Path $stage 'payload.exe'; $failed=Join-Path $stage 'failed.exe'; $swapped=$false; $started=$null; $keep=$false; $lock=$null; $taken=$false
function Notify([string]$text){Add-Type -AssemblyName System.Windows.Forms;[void][Windows.Forms.MessageBox]::Show($text,'Roblox Tool updater')}
try {
 $p=Get-Process -Id ([int]$env:RTU_PARENT) -ErrorAction SilentlyContinue; if($p){if(!$p.WaitForExit(30000)){throw 'The old launcher did not exit. No files were replaced.'}}
 $lock=New-Object Threading.Mutex($false,'Local\RobloxToolExecutableV441');try{$taken=$lock.WaitOne(0)}catch [Threading.AbandonedMutexException]{$taken=$true};if(!$taken){throw 'Another launcher is open. Close it and retry.'}
 foreach($path in @($target,$new)){ $item=Get-Item -LiteralPath $path; if($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)){throw 'Unexpected application path.'}}
 if((Get-FileHash -LiteralPath $new -Algorithm SHA256).Hash.ToLowerInvariant() -cne $env:RTU_HASH){throw 'Staged file integrity check failed.'}
 if(Test-Path -LiteralPath $backup){$item=Get-Item -LiteralPath $backup;if($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)){throw 'Unexpected backup path.'}}
 [IO.File]::Replace($new,$target,$backup,$false);$swapped=$true
 $lock.ReleaseMutex();$taken=$false
 $env:RT_UPDATE_READY=$ready
 $started=Start-Process -FilePath $target -ArgumentList '--after-update' -PassThru
 $deadline=[DateTime]::UtcNow.AddSeconds(60)
 while([DateTime]::UtcNow -lt $deadline){if(Test-Path -LiteralPath $ready){break};$started.Refresh();if($started.HasExited){throw 'The new application exited before opening its dashboard.'};Start-Sleep -Milliseconds 250}
 if(!(Test-Path -LiteralPath $ready)){$keep=$true;Notify 'The dashboard has not reported readiness yet. The previous executable is preserved. Close the application and use Restore previous version if needed.';return}
} catch {
 $message=$_.Exception.Message
 if($swapped){
   try{if($started){$started.Refresh();if(!$started.HasExited){throw 'The new process is still running; close it before restoring.'}};if(!$taken){try{$taken=$lock.WaitOne(0)}catch [Threading.AbandonedMutexException]{$taken=$true};if(!$taken){throw 'Another launcher is open.'}};[IO.File]::Replace($backup,$target,$failed,$false);$swapped=$false; $lock.ReleaseMutex();$taken=$false;Remove-Item Env:RT_UPDATE_READY -ErrorAction SilentlyContinue;Start-Process -FilePath $target -ArgumentList '--after-update';Notify ('Update failed; previous executable restored. '+$message)}catch{$keep=$true;Notify ('Update failed. Previous executable is preserved at '+$backup+'. '+$message+' / '+$_.Exception.Message)}
 }else{Notify ('Update cancelled; current executable was not replaced. '+$message)}
} finally {if($taken){$lock.ReleaseMutex()};if($lock){$lock.Dispose()};if(!$keep){Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue}}`

func beginReplacement(target string, m *updates.Manifest, rollback bool) error {
	info, e := os.Lstat(target)
	if e != nil || !info.Mode().IsRegular() || info.Mode()&os.ModeSymlink != 0 {
		return fmt.Errorf("cannot update this application path")
	}
	stage, e := os.MkdirTemp(filepath.Dir(target), ".robloxtool-update-")
	if e != nil {
		return e
	}
	handed := false
	defer func() {
		if !handed {
			os.RemoveAll(stage)
		}
	}()
	payload := filepath.Join(stage, "payload.exe")
	f, e := os.OpenFile(payload, os.O_CREATE|os.O_EXCL|os.O_WRONLY, 0600)
	if e != nil {
		return e
	}
	if rollback {
		p := target + ".previous"
		s, er := os.Lstat(p)
		if er != nil || !s.Mode().IsRegular() || s.Mode()&os.ModeSymlink != 0 || s.Size() > updates.MaxAsset {
			f.Close()
			return fmt.Errorf("no valid previous executable")
		}
		var old *os.File
		old, e = os.Open(p)
		if e == nil {
			_, e = io.Copy(f, old)
			old.Close()
		}
	} else {
		e = updates.Download(f, *m)
	}
	if e == nil {
		e = f.Sync()
	}
	ce := f.Close()
	if e == nil {
		e = ce
	}
	if e != nil {
		return e
	}
	sum, e := hashFile(payload)
	if e != nil {
		return e
	}
	if !rollback && sum != m.SHA256 {
		return fmt.Errorf("download hash changed")
	}
	c, e := common.PS(helperScript, "RTU_TARGET="+target, "RTU_STAGE="+stage, "RTU_HASH="+sum, "RTU_PARENT="+fmt.Sprint(os.Getpid()))
	if e != nil {
		return e
	}
	if e = c.Start(); e != nil {
		return e
	}
	handed = true
	_ = c.Process.Release()
	return nil
}

func checkUpdate(target, dir string, manual bool) bool {
	key, e := updates.PublicKey(releasePublicKey)
	if e != nil {
		if manual {
			notice("This development build has no configured release signing key. Install a trusted release build to enable automatic updates.")
		}
		return false
	}
	if !manual && exists(filepath.Join(dir, "auto-disabled")) {
		return false
	}
	m, e := updates.Check(key)
	if e != nil {
		if manual {
			notice("Could not check for updates. The current version will continue to work.\n\n" + e.Error())
		}
		return false
	}
	if !updates.Newer(m.Version, currentVersion) {
		if manual {
			notice("No newer signed release is available. Installed: " + currentVersion)
		}
		return false
	}
	skip := filepath.Join(dir, "skip-version.txt")
	if !manual {
		if b, e := os.ReadFile(skip); e == nil && strings.TrimSpace(string(b)) == m.Version {
			return false
		}
	}
	notes := []rune(m.Notes)
	if len(notes) > 1800 {
		notes = append(notes[:1800], []rune("\n…")...)
	}
	result := common.Dialog("Installed: "+currentVersion+"\nAvailable: "+m.Version+"\n\n"+string(notes)+"\n\nYes: Download & install now\nNo: Skip this version\nCancel: Remind me next time\n\nAccounts and macros remain unchanged. Download may take up to two minutes.", "Roblox Tool — update available", 0x23|0x100)
	if result == 7 {
		if e = os.WriteFile(skip, []byte(m.Version), 0600); e != nil {
			notice("Could not save skipped version: " + e.Error())
		}
		return false
	}
	if result != 6 {
		return false
	}
	if e = beginReplacement(target, &m, false); e != nil {
		notice("Update could not be staged. Current executable is unchanged.\n\n" + e.Error())
		return false
	}
	return true
}
func restore(target string) bool {
	if !exists(target + ".previous") {
		notice("No previous executable is available.")
		return false
	}
	if common.Dialog("Restore the previous executable and restart? Saved accounts and macros are not removed.", "Roblox Tool — restore", 0x24|0x100) != 6 {
		return false
	}
	if e := beginReplacement(target, nil, true); e != nil {
		notice("Restore could not be staged: " + e.Error())
		return false
	}
	return true
}

// Wait briefly for the helper to receive the process handle before exit; the
// helper also handles the case where this process has already terminated.
func finishUpdate() { time.Sleep(150 * time.Millisecond) }
