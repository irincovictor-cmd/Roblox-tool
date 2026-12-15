package common

import (
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"syscall"
	"unsafe"
)

const Version = "V44.1 Preview"
const Hidden = 0x08000000 // CREATE_NO_WINDOW, no changes to PowerShell policy
var msg = syscall.NewLazyDLL("user32.dll").NewProc("MessageBoxW")

func Dialog(body, title string, flags uintptr) uintptr {
	b, _ := syscall.UTF16PtrFromString(body)
	t, _ := syscall.UTF16PtrFromString(title)
	v, _, _ := msg.Call(0, uintptr(unsafe.Pointer(b)), uintptr(unsafe.Pointer(t)), flags)
	return v
}
func Error(err error) { Dialog(err.Error(), "Roblox Tool - error", 0x10) }
func Local() (string, error) {
	p := os.Getenv("LOCALAPPDATA")
	if p == "" || !filepath.IsAbs(p) {
		return "", fmt.Errorf("Windows LocalAppData is unavailable")
	}
	return p, nil
}
func PowerShell() (string, error) {
	root := os.Getenv("SystemRoot")
	if root == "" || !filepath.IsAbs(root) {
		return "", fmt.Errorf("Windows SystemRoot is unavailable")
	}
	p := filepath.Join(root, "System32", "WindowsPowerShell", "v1.0", "powershell.exe")
	if _, e := os.Stat(p); e != nil {
		return "", fmt.Errorf("Windows PowerShell 5.1 is required: %w", e)
	}
	return p, nil
}
func PS(script string, env ...string) (*exec.Cmd, error) {
	p, e := PowerShell()
	if e != nil {
		return nil, e
	}
	c := exec.Command(p, "-NoLogo", "-NoProfile", "-NonInteractive", "-STA", "-Command", script)
	c.SysProcAttr = &syscall.SysProcAttr{CreationFlags: Hidden, HideWindow: true}
	c.Env = append(os.Environ(), env...)
	return c, nil
}

// Refuse symlink/reparse-point targets (the directory is owned by the current user).
func Dir(path string) error {
	if err := os.MkdirAll(path, 0700); err != nil {
		return err
	}
	s, e := os.Lstat(path)
	if e != nil {
		return e
	}
	if !s.IsDir() || s.Mode()&os.ModeSymlink != 0 {
		return fmt.Errorf("Unexpected directory: %s", path)
	}
	return nil
}
func Write(path string, data []byte) error {
	if old, e := os.ReadFile(path); e == nil && string(old) == string(data) {
		return nil
	}
	if s, e := os.Lstat(path); e == nil && (!s.Mode().IsRegular() || s.Mode()&os.ModeSymlink != 0) {
		return fmt.Errorf("Unexpected file: %s", path)
	}
	tmp, e := os.CreateTemp(filepath.Dir(path), ".robloxtool-*")
	if e != nil {
		return e
	}
	name := tmp.Name()
	defer os.Remove(name)
	if _, e = tmp.Write(data); e != nil {
		tmp.Close()
		return e
	}
	if e = tmp.Close(); e != nil {
		return e
	}
	// Windows rename cannot reliably replace a locked file. Return the error; leave old version untouched.
	if e = os.Rename(name, path); e != nil {
		return fmt.Errorf("Cannot replace %s. Close the tool and retry: %w", path, e)
	}
	return nil
}
func QuotePS(s string) string { return "'" + strings.ReplaceAll(s, "'", "''") + "'" }
