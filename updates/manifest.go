package updates

import (
	"crypto/ed25519"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"regexp"
	"strconv"
	"strings"
)

const Repository = "irincovictor-cmd/Roblox-tool-releases"
const Asset = "RobloxTool.exe"
const MaxAsset = 64 << 20
const MaxManifest = 128 << 10

// Stable numeric tags only, e.g. v44.1.0. CI builds are not releases.
var versionRE = regexp.MustCompile(`^v(0|[1-9][0-9]{0,5})\.(0|[1-9][0-9]{0,5})\.(0|[1-9][0-9]{0,5})$`)
var digestRE = regexp.MustCompile(`^[0-9a-f]{64}$`)

type Manifest struct {
	Version    string `json:"version"`
	Repository string `json:"repository"`
	Asset      string `json:"asset"`
	SHA256     string `json:"sha256"`
	Size       int64  `json:"size"`
	Notes      string `json:"notes"`
}
type Envelope struct {
	Payload   []byte `json:"payload"`
	Signature []byte `json:"signature"`
}

func Version(v string) ([3]int, error) {
	var result [3]int
	m := versionRE.FindStringSubmatch(v)
	if m == nil {
		return result, errors.New("invalid release version")
	}
	for i := range result {
		result[i], _ = strconv.Atoi(m[i+1])
	}
	return result, nil
}
func Newer(candidate, current string) bool {
	a, e := Version(candidate)
	b, f := Version(current)
	if e != nil || f != nil {
		return false
	}
	for i := range a {
		if a[i] != b[i] {
			return a[i] > b[i]
		}
	}
	return false
}
func (m Manifest) Validate() error {
	if _, e := Version(m.Version); e != nil {
		return e
	}
	if m.Repository != Repository || m.Asset != Asset {
		return errors.New("unexpected release source or asset")
	}
	if !digestRE.MatchString(m.SHA256) || m.Size <= 0 || m.Size > MaxAsset {
		return errors.New("invalid release size or hash")
	}
	if len(m.Notes) > 6000 || strings.ContainsRune(m.Notes, 0) {
		return errors.New("invalid release notes")
	}
	return nil
}
func PublicKey(s string) (ed25519.PublicKey, error) {
	b, e := hex.DecodeString(s)
	if e != nil || len(b) != ed25519.PublicKeySize {
		return nil, errors.New("release public key is not configured or invalid")
	}
	return ed25519.PublicKey(b), nil
}
func Verify(raw []byte, key ed25519.PublicKey) (Manifest, error) {
	var m Manifest
	var env Envelope
	if len(raw) > MaxManifest || len(key) != ed25519.PublicKeySize {
		return m, errors.New("invalid manifest or key")
	}
	if e := json.Unmarshal(raw, &env); e != nil {
		return m, e
	}
	if !ed25519.Verify(key, env.Payload, env.Signature) {
		return m, errors.New("release signature did not verify")
	}
	if e := json.Unmarshal(env.Payload, &m); e != nil {
		return m, e
	}
	return m, m.Validate()
}
func Sign(m Manifest, key ed25519.PrivateKey) ([]byte, error) {
	if e := m.Validate(); e != nil {
		return nil, e
	}
	if len(key) != ed25519.PrivateKeySize {
		return nil, errors.New("invalid signing key")
	}
	payload, e := json.Marshal(m)
	if e != nil {
		return nil, e
	}
	return json.MarshalIndent(Envelope{payload, ed25519.Sign(key, payload)}, "", "  ")
}
func CopyVerified(dst io.Writer, src io.Reader, m Manifest) error {
	h := sha256.New()
	n, e := io.Copy(io.MultiWriter(dst, h), io.LimitReader(src, m.Size+1))
	if e != nil {
		return e
	}
	if n != m.Size || hex.EncodeToString(h.Sum(nil)) != m.SHA256 {
		return fmt.Errorf("download does not match signed length or SHA-256")
	}
	return nil
}
func EncodeKey(k ed25519.PrivateKey) string { return base64.StdEncoding.EncodeToString(k) }
