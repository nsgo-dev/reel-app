package main

import (
	"net/http"

	"github.com/nsgo-dev/nsgo/updater/updatehttp"
)

// useUpdaterHTTP hands NSGo's updater Go's HTTP client on macOS, where NSGo v0.7.0 reads the release manifest only through a URLSession transport that the app's other services install, and Reel uses none of them, so every check would fail with "no HTTP client" (https://github.com/nsgo-dev/nsgo/issues/4971). Go's client follows the proxy environment variables rather than the system's proxy settings. Remove this once NSGo installs the transport itself.
func useUpdaterHTTP() {
	updatehttp.Use(&http.Client{})
}
