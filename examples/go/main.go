package main

import (
	"encoding/json"
	"fmt"
	"io"
	"os"
)

type service struct {
	Name    string `json:"name"`
	Ready   int    `json:"ready"`
	Desired int    `json:"desired"`
}

func readSnapshot(filename string) ([]service, error) {
	data, err := os.ReadFile(filename)
	if err != nil {
		return nil, err
	}
	var snapshot struct {
		Services []service `json:"services"`
	}
	if err := json.Unmarshal(data, &snapshot); err != nil {
		return nil, err
	}
	if len(snapshot.Services) == 0 {
		return nil, fmt.Errorf("no services in rollout snapshot")
	}
	for _, item := range snapshot.Services {
		if item.Name == "" || item.Desired <= 0 || item.Ready < 0 {
			return nil, fmt.Errorf("invalid service name or replica counts: %+v", item)
		}
	}
	return snapshot.Services, nil
}

func run(args []string, stdout, stderr io.Writer) int {
	if len(args) != 1 {
		_, _ = fmt.Fprintln(stderr, "usage: rollout-check <snapshot.json>")
		return 2
	}
	services, err := readSnapshot(args[0])
	if err != nil {
		_, _ = fmt.Fprintf(stderr, "invalid rollout snapshot: %v\n", err)
		return 2
	}
	blocked := 0
	var report []byte
	for _, item := range services {
		status := "READY"
		if item.Ready < item.Desired {
			status = "WAIT"
			blocked++
		}
		report = fmt.Appendf(report, "%s %s (%d/%d replicas ready)\n", status, item.Name, item.Ready, item.Desired)
	}
	exitCode := 0
	if blocked > 0 {
		report = fmt.Appendf(report, "Rollout blocked: %d service(s) still rolling out\n", blocked)
		exitCode = 1
	} else {
		report = fmt.Appendf(report, "Rollout ready: %d service(s)\n", len(services))
	}
	if _, err := stdout.Write(report); err != nil {
		_, _ = fmt.Fprintf(stderr, "cannot write rollout report: %v\n", err)
		return 2
	}
	return exitCode
}

func main() {
	os.Exit(run(os.Args[1:], os.Stdout, os.Stderr))
}
