package main

import (
	"encoding/json"
	"fmt"
	"os"
)

func countTasks(data []byte) (int, error) {
	var tasks []string
	if err := json.Unmarshal(data, &tasks); err != nil {
		return 0, err
	}
	return len(tasks), nil
}

func main() {
	if len(os.Args) != 2 {
		fmt.Fprintln(os.Stderr, "usage: task-count <tasks.json>")
		os.Exit(2)
	}

	data, err := os.ReadFile(os.Args[1])
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}

	total, err := countTasks(data)
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	fmt.Printf("%d tasks\n", total)
}
