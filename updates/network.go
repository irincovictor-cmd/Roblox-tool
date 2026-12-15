package updates

import (
	"crypto/ed25519"
	"fmt"
	"io"
	"net/http"
	"time"
)

func AllowedURL(r *http.Request) bool {
	if r.URL.Scheme != "https" || r.URL.User != nil || r.URL.Port() != "" {
		return false
	}
	switch r.URL.Hostname() {
	case "github.com", "release-assets.githubusercontent.com", "objects.githubusercontent.com":
		return true
	}
	return false
}
func client(timeout time.Duration) *http.Client {
	return &http.Client{Timeout: timeout, CheckRedirect: func(r *http.Request, via []*http.Request) error {
		if len(via) >= 5 || !AllowedURL(r) {
			return fmt.Errorf("unexpected release redirect")
		}
		return nil
	}}
}
func get(c *http.Client, url string) (*http.Response, error) {
	r, e := http.NewRequest(http.MethodGet, url, nil)
	if e != nil {
		return nil, e
	}
	if !AllowedURL(r) {
		return nil, fmt.Errorf("invalid release URL")
	}
	r.Header.Set("User-Agent", "RobloxTool-Updater")
	r.Header.Set("Accept-Encoding", "identity")
	res, e := c.Do(r)
	if e != nil {
		return nil, e
	}
	if res.StatusCode != http.StatusOK {
		res.Body.Close()
		return nil, fmt.Errorf("release server returned HTTP %d", res.StatusCode)
	}
	return res, nil
}
func Check(key ed25519.PublicKey) (Manifest, error) {
	res, e := get(client(5*time.Second), "https://github.com/"+Repository+"/releases/latest/download/update.json")
	if e != nil {
		return Manifest{}, e
	}
	defer res.Body.Close()
	raw, e := io.ReadAll(io.LimitReader(res.Body, MaxManifest+1))
	if e != nil {
		return Manifest{}, e
	}
	return Verify(raw, key)
}
func Download(dst io.Writer, m Manifest) error {
	if e := m.Validate(); e != nil {
		return e
	}
	res, e := get(client(2*time.Minute), "https://github.com/"+Repository+"/releases/download/"+m.Version+"/"+Asset)
	if e != nil {
		return e
	}
	defer res.Body.Close()
	return CopyVerified(dst, res.Body, m)
}
