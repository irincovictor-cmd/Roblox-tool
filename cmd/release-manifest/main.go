// This developer-only utility never runs on a user's machine.
package main

import (
	"crypto/ed25519"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"fmt"
	"os"
	"robloxtool.local/v44/updates"
)

func run() error {
	if len(os.Args) == 3 && os.Args[1] == "keygen" {
		pub, priv, e := ed25519.GenerateKey(rand.Reader)
		if e != nil {
			return e
		}
		f, e := os.OpenFile(os.Args[2], os.O_WRONLY|os.O_CREATE|os.O_EXCL, 0600)
		if e != nil {
			return e
		}
		_, e = f.WriteString(updates.EncodeKey(priv))
		ce := f.Close()
		if e != nil {
			return e
		}
		if ce != nil {
			return ce
		}
		fmt.Println(hex.EncodeToString(pub))
		return nil
	}
	if len(os.Args) != 6 || os.Args[1] != "sign" {
		return fmt.Errorf("usage: release-manifest keygen PRIVATE_KEY_FILE | sign v44.1.0 EXE NOTES_FILE OUTPUT_JSON (RT_SIGNING_KEY env required)")
	}
	key, e := base64.StdEncoding.DecodeString(os.Getenv("RT_SIGNING_KEY"))
	if e != nil || len(key) != ed25519.PrivateKeySize {
		return fmt.Errorf("RT_SIGNING_KEY missing or invalid")
	}
	pub, e := updates.PublicKey(os.Getenv("RT_UPDATE_PUBLIC_KEY"))
	if e != nil || !ed25519.PrivateKey(key).Public().(ed25519.PublicKey).Equal(pub) {
		return fmt.Errorf("signing key does not match configured public key")
	}
	info, e := os.Stat(os.Args[3])
	if e != nil || info.Size() <= 0 || info.Size() > updates.MaxAsset {
		return fmt.Errorf("invalid executable size")
	}
	data, e := os.ReadFile(os.Args[3])
	if e != nil {
		return e
	}
	notes, e := os.ReadFile(os.Args[4])
	if e != nil {
		return e
	}
	sum := sha256.Sum256(data)
	m := updates.Manifest{Version: os.Args[2], Repository: updates.Repository, Asset: updates.Asset, SHA256: hex.EncodeToString(sum[:]), Size: int64(len(data)), Notes: string(notes)}
	raw, e := updates.Sign(m, ed25519.PrivateKey(key))
	if e != nil {
		return e
	}
	return os.WriteFile(os.Args[5], raw, 0644)
}
func main() {
	if e := run(); e != nil {
		fmt.Fprintln(os.Stderr, e)
		os.Exit(1)
	}
}
