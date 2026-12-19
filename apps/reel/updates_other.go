//go:build !darwin

package main

// useUpdaterHTTP leaves NSGo's updater on the platform's HTTP client, which NSGo installs itself outside macOS.
func useUpdaterHTTP() {}
