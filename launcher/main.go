package main

import (
	"crypto/sha256"
	_ "embed"
	"fmt"
	"os"
	"path/filepath"
	"robloxtool.local/v44/common"
)

//go:embed engine.bat
var engine []byte

func run() error {
	local, e := common.Local()
	if e != nil {
		return e
	}
	// Each build has its own immutable runtime directory; V43 macros remain in their existing data directory.
	id := fmt.Sprintf("v44-%x", sha256.Sum256(engine))
	base := filepath.Join(local, "RobloxToolRuntime")
	if e = common.Dir(base); e != nil {
		return e
	}
	dir := filepath.Join(base, id)
	if e = common.Dir(dir); e != nil {
		return e
	}
	bat := filepath.Join(dir, "Roblox Tool.bat")
	if e = common.Write(bat, engine); e != nil {
		return e
	}
	const script = `$ErrorActionPreference='Stop'; try { $l=Get-Content -LiteralPath $env:RCP -Encoding UTF8; $i=[Array]::IndexOf($l,':PS'); $j=[Array]::IndexOf($l,':POWERSHELL'); if($i -lt 0 -or $j -le $i){throw 'Embedded dashboard is invalid.'}; & ([scriptblock]::Create(($l[($i+1)..($j-1)] -join [Environment]::NewLine))) } catch { Add-Type -AssemblyName System.Windows.Forms; [void][Windows.Forms.MessageBox]::Show($_.Exception.Message,'Roblox Tool startup error'); exit 1 }`
	c, e := common.PS(script, "RCP="+bat, "ROBLOX_MULTI_BAT="+bat, "ROBLOX_LAUNCHER_MODE=")
	if e != nil {
		return e
	}
	c.Dir = dir
	if e = c.Start(); e != nil {
		return e
	}
	return c.Process.Release()
}
func main() {
	if e := run(); e != nil {
		common.Error(e)
		os.Exit(1)
	}
}
