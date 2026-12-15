package updates

import (
	"bytes"
	"crypto/ed25519"
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"net/http"
	"testing"
)

func TestVersions(t *testing.T) {
	for _, x := range []struct {
		a, b string
		want bool
	}{{"v44.10.0", "v44.2.0", true}, {"v44.1.0", "v44.1.0", false}, {"v44.0.0", "v44.1.0", false}, {"v45.0.0", "v44.99.0", true}, {"v45.0.0-preview", "v44.1.0", false}, {"v044.1.0", "v44.1.0", false}} {
		if Newer(x.a, x.b) != x.want {
			t.Fatalf("wrong ordering: %v", x)
		}
	}
}
func TestSignedManifest(t *testing.T) {
	pub, key, _ := ed25519.GenerateKey(rand.Reader)
	data := []byte("test executable")
	sum := sha256.Sum256(data)
	m := Manifest{"v44.2.0", Repository, Asset, hex.EncodeToString(sum[:]), int64(len(data)), "notes"}
	raw, e := Sign(m, key)
	if e != nil {
		t.Fatal(e)
	}
	got, e := Verify(raw, pub)
	if e != nil || got != m {
		t.Fatal(got, e)
	}
	var dst bytes.Buffer
	if e = CopyVerified(&dst, bytes.NewReader(data), got); e != nil || !bytes.Equal(dst.Bytes(), data) {
		t.Fatal(e)
	}
	for _, b := range [][]byte{[]byte("wrong payload!!"), append(append([]byte{}, data...), 0), data[:3]} {
		if CopyVerified(&bytes.Buffer{}, bytes.NewReader(b), got) == nil {
			t.Fatal("accepted invalid bytes")
		}
	}
	var env Envelope
	json.Unmarshal(raw, &env)
	env.Payload[0] ^= 1
	tampered, _ := json.Marshal(env)
	if _, e = Verify(tampered, pub); e == nil {
		t.Fatal("accepted modified signed payload")
	}
	other, _, _ := ed25519.GenerateKey(rand.Reader)
	if _, e = Verify(raw, other); e == nil {
		t.Fatal("accepted wrong key")
	}
	for _, wrong := range []string{"someone/else", "irincovictor-cmd/Roblox-tool-releases"} {
		m.Repository = wrong
		if _, e = Sign(m, key); e == nil {
			t.Fatal("accepted wrong origin:", wrong)
		}
	}
}
func TestRedirectPolicy(t *testing.T) {
	for _, x := range []struct {
		url  string
		want bool
	}{{"https://github.com/foo", true}, {"https://release-assets.githubusercontent.com/foo", true}, {"http://github.com/foo", false}, {"https://github.com.evil.test/foo", false}, {"https://github.com:444/foo", false}, {"https://a@github.com/foo", false}} {
		r, _ := http.NewRequest("GET", x.url, nil)
		if AllowedURL(r) != x.want {
			t.Fatalf("wrong redirect decision: %s", x.url)
		}
	}
}
