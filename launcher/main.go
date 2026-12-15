package main

import (
	"crypto/sha256"
	_ "embed"
	"errors"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"robloxtool.local/v44/common"
	"runtime"
	"syscall"
	"unsafe"
)

//go:embed engine.bat
var engine []byte

func acquireLauncher() (syscall.Handle, error) {
	name, _ := syscall.UTF16PtrFromString(`Local\RobloxToolExecutableV441`)
	proc := syscall.NewLazyDLL("kernel32.dll").NewProc("CreateMutexW")
	h, _, e := proc.Call(0, 0, uintptr(unsafe.Pointer(name)))
	if h == 0 {
		return 0, e
	}
	handle := syscall.Handle(h)
	status, e := syscall.WaitForSingleObject(handle, 0)
	if e != nil || (status != syscall.WAIT_OBJECT_0 && status != 0x80) {
		syscall.CloseHandle(handle)
		return 0, fmt.Errorf("Roblox Tool is already open or updating.")
	}
	return handle, nil
}
func releaseLauncher(h syscall.Handle) {
	syscall.NewLazyDLL("kernel32.dll").NewProc("ReleaseMutex").Call(uintptr(h))
	syscall.CloseHandle(h)
}
func legacyDashboardBusy() bool {
	name, _ := syscall.UTF16PtrFromString(`Local\RobloxControlPanelV22`)
	p := syscall.NewLazyDLL("kernel32.dll").NewProc("OpenMutexW")
	h, _, e := p.Call(0x00100000|1, 0, uintptr(unsafe.Pointer(name)))
	if h == 0 {
		return e != syscall.Errno(2)
	}
	defer syscall.CloseHandle(syscall.Handle(h))
	status, err := syscall.WaitForSingleObject(syscall.Handle(h), 0)
	if err == nil && (status == syscall.WAIT_OBJECT_0 || status == 0x80) {
		syscall.NewLazyDLL("kernel32.dll").NewProc("ReleaseMutex").Call(h)
		return false
	}
	return true
}
func run() error {
	runtime.LockOSThread()
	defer runtime.UnlockOSThread()
	lock, e := acquireLauncher()
	if e != nil {
		return e
	}
	defer releaseLauncher(lock)
	if legacyDashboardBusy() {
		return fmt.Errorf("Close the existing Roblox Tool dashboard before opening this executable.")
	}
	local, e := common.Local()
	if e != nil {
		return e
	}
	target, e := os.Executable()
	if e != nil {
		return e
	}
	dirSettings, e := settings(local)
	if e != nil {
		return e
	}
	after := len(os.Args) == 2 && os.Args[1] == "--after-update"
	if len(os.Args) > 1 && !after {
		return fmt.Errorf("unknown launcher option")
	}
	if !after && checkUpdate(target, dirSettings, false) {
		finishUpdate()
		return nil
	}
	id := fmt.Sprintf("v441-%x", sha256.Sum256(engine))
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
	startupLog := filepath.Join(base, "startup.log")
	_ = os.WriteFile(startupLog, []byte("Launcher starting dashboard\r\n"), 0600)
	ready := os.Getenv("RT_UPDATE_READY")
	if !after {
		ready = ""
	}
	for {
		c, e := common.PS(script, "RCP="+bat, "ROBLOX_MULTI_BAT="+bat, "ROBLOX_LAUNCHER_MODE=", "RT_UPDATE_READY="+ready, "RT_UPDATE_SETTINGS="+dirSettings, "RT_STARTUP_LOG="+startupLog)
		if e != nil {
			return e
		}
		// CREATE_NO_WINDOW suppresses the console; SW_HIDE can hide the first GUI window.
		c.SysProcAttr.HideWindow = false
		c.Dir = dir
		e = c.Run()
		ready = ""
		if e == nil {
			return nil
		}
		var exit *exec.ExitError
		if !errors.As(e, &exit) {
			return e
		}
		switch exit.ExitCode() {
		case 44:
			if checkUpdate(target, dirSettings, true) {
				finishUpdate()
				return nil
			}
		case 45:
			if restore(target) {
				finishUpdate()
				return nil
			}
		default:
			return fmt.Errorf("dashboard exited with code %d", exit.ExitCode())
		}
	}
}
func main() {
	if e := run(); e != nil {
		common.Error(e)
		os.Exit(1)
	}
}
