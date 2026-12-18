package main

import "testing"

func TestCountTasks(t *testing.T) {
	total, err := countTasks([]byte(`["build","test","release"]`))
	if err != nil {
		t.Fatal(err)
	}
	if total != 3 {
		t.Errorf("got %d tasks, want 3", total)
	}
}

func TestCountTasksRejectsInvalidJSON(t *testing.T) {
	if _, err := countTasks([]byte(`["build",]`)); err == nil {
		t.Fatal("expected invalid JSON to return an error")
	}
}
