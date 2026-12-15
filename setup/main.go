package main

import (
	_ "embed"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"robloxtool.local/v44/common"
	"strconv"
)

//go:embed RobloxTool.exe
var app []byte

//go:embed RobloxTool.ico
var icon []byte

const installScript = `$ErrorActionPreference='Stop'; $root=$env:RT_INSTALL; $exe=Join-Path $root 'RobloxTool.exe'; $ico=Join-Path $root 'RobloxTool.ico'; $un=Join-Path $root 'Uninstall.exe'; $ws=New-Object -ComObject WScript.Shell; $desktop=[Environment]::GetFolderPath('DesktopDirectory'); $programs=[Environment]::GetFolderPath('Programs'); foreach($folder in @($desktop,$programs)){if(-not $folder){throw 'Windows shortcut folder is missing.'}; $path=Join-Path $folder 'Roblox Tool V44.lnk'; if(Test-Path -LiteralPath $path){$old=$ws.CreateShortcut($path); if($old.TargetPath -ne $exe){throw ('Shortcut already belongs to another installation: '+$path)}}; $s=$ws.CreateShortcut($path); $s.TargetPath=$exe; $s.WorkingDirectory=$root; $s.IconLocation=$ico+',0'; $s.Description='Roblox Tool V44.1 Preview'; $s.Save()}; $key='HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\RobloxToolV44'; New-Item -Path $key -Force|Out-Null; $values=@{DisplayName='Roblox Tool V44.1 Preview';DisplayVersion='44.1-preview';Publisher='Roblox Tool (unofficial)';InstallLocation=$root;DisplayIcon=$ico;UninstallString=('"'+$un+'" --uninstall')}; foreach($name in $values.Keys){New-ItemProperty -Path $key -Name $name -Value $values[$name] -PropertyType String -Force|Out-Null}; foreach($name in @('NoModify','NoRepair')){New-ItemProperty -Path $key -Name $name -Value 1 -PropertyType DWord -Force|Out-Null}`
const uninstallScript = `$ErrorActionPreference='Stop'; try { $root=$env:RT_INSTALL; $exe=Join-Path $root 'RobloxTool.exe'; $p=Get-Process -Id ([int]$env:RT_UNINSTALL_PID) -ErrorAction SilentlyContinue; if($p){$p.WaitForExit()}; $ws=New-Object -ComObject WScript.Shell; foreach($folder in @([Environment]::GetFolderPath('DesktopDirectory'),[Environment]::GetFolderPath('Programs'))){if($folder){$path=Join-Path $folder 'Roblox Tool V44.lnk'; if(Test-Path -LiteralPath $path){$s=$ws.CreateShortcut($path);if($s.TargetPath -eq $exe){Remove-Item -LiteralPath $path -Force}}}}; foreach($name in @('RobloxTool.exe','RobloxTool.ico','Uninstall.exe','RobloxTool.exe.previous')){$file=Join-Path $root $name;if(Test-Path -LiteralPath $file){Remove-Item -LiteralPath $file -Force}}; $key='HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\RobloxToolV44'; if(Test-Path -LiteralPath $key){Remove-Item -LiteralPath $key -Recurse -Force}; if((Test-Path -LiteralPath $root) -and -not @(Get-ChildItem -LiteralPath $root -Force).Count){Remove-Item -LiteralPath $root}; Add-Type -AssemblyName System.Windows.Forms;[void][Windows.Forms.MessageBox]::Show('Roblox Tool removed. Your accounts, macros and portable runtime cache were kept.','Roblox Tool') } catch {Add-Type -AssemblyName System.Windows.Forms;[void][Windows.Forms.MessageBox]::Show($_.Exception.Message,'Uninstall error');exit 1}`

func installRoot() (string, error) {
	local, e := common.Local()
	if e != nil {
		return "", e
	}
	return filepath.Join(local, "Programs", "Roblox Tool"), nil
}
func install() error {
	root, e := installRoot()
	if e != nil {
		return e
	}
	if _, e = common.PowerShell(); e != nil {
		return e
	}
	if common.Dialog("Install Roblox Tool V44.1 Preview for your Windows account?\n\nClose older versions first. Desktop and Start menu shortcuts will be created. Existing accounts and macros are kept.\n\nInstall location: "+root, "Roblox Tool Setup", 0x21) != 1 {
		return nil
	}
	if e = common.Dir(root); e != nil {
		return e
	}
	self, e := os.Executable()
	if e != nil {
		return e
	}
	un, e := os.ReadFile(self)
	if e != nil {
		return e
	}
	for _, f := range []struct {
		name string
		data []byte
	}{{"RobloxTool.exe", app}, {"RobloxTool.ico", icon}, {"Uninstall.exe", un}} {
		if e = common.Write(filepath.Join(root, f.name), f.data); e != nil {
			return e
		}
	}
	c, e := common.PS(installScript, "RT_INSTALL="+root)
	if e != nil {
		return e
	}
	if out, e := c.CombinedOutput(); e != nil {
		return fmt.Errorf("Files were copied, but Windows integration failed: %w\n%s", e, out)
	}
	exe := filepath.Join(root, "RobloxTool.exe")
	cmd := exec.Command(exe)
	cmd.Dir = root
	if e = cmd.Start(); e != nil {
		return fmt.Errorf("Installation completed, but the tool could not open: %w", e)
	}
	return cmd.Process.Release()
}
func uninstall() error {
	root, e := installRoot()
	if e != nil {
		return e
	}
	if common.Dialog("Uninstall Roblox Tool?\n\nClose the dashboard and launcher console first. Accounts and macros will remain saved.", "Roblox Tool Uninstall", 0x21) != 1 {
		return nil
	}
	c, e := common.PS(uninstallScript, "RT_INSTALL="+root, "RT_UNINSTALL_PID="+strconv.Itoa(os.Getpid()))
	if e != nil {
		return e
	}
	if e = c.Start(); e != nil {
		return e
	}
	return c.Process.Release()
}
func main() {
	var e error
	if len(os.Args) == 2 && os.Args[1] == "--uninstall" {
		e = uninstall()
	} else if len(os.Args) == 1 {
		e = install()
	} else {
		e = fmt.Errorf("Unknown setup option")
	}
	if e != nil {
		common.Error(e)
		os.Exit(1)
	}
}
