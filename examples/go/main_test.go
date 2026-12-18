package main

import (
	"bytes"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestRun(t *testing.T) {
	cases := []struct {
		name, snapshot, report string
		code                   int
	}{
		{"ready", `{"services":[{"name":"checkout","ready":3,"desired":3}]}`, "Rollout ready", 0},
		{"pending", `{"services":[{"name":"checkout","ready":1,"desired":3}]}`, "WAIT checkout (1/3 replicas ready)", 1},
		{"empty", `{"services":[]}`, "no services in rollout snapshot", 2},
		{"malformed", `{"services":[}`, "invalid rollout snapshot", 2},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			path := filepath.Join(t.TempDir(), "snapshot.json")
			if err := os.WriteFile(path, []byte(tc.snapshot), 0600); err != nil {
				t.Fatal(err)
			}
			var output bytes.Buffer
			if code := run([]string{path}, &output, &output); code != tc.code {
				t.Fatalf("got exit code %d, want %d. Output: %s", code, tc.code, &output)
			}
			if !strings.Contains(output.String(), tc.report) {
				t.Errorf("got %q, want %q in the output", output.String(), tc.report)
			}
		})
	}
}
