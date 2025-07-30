package changelog

import (
	"html/template"
	"os"
	"path/filepath"

	"github.com/russross/blackfriday/v2"
)

func LoadChangelog() (template.HTML, error) {
	// Find the project root and read the CHANGELOG.md file directly
	// This replaces the embed approach since relative paths aren't supported in embed directives
	projectRoot := findProjectRoot()
	changelogPath := filepath.Join(projectRoot, "CHANGELOG.md")

	changelog, err := os.ReadFile(changelogPath)
	if err != nil {
		return "", err
	}

	// Use the correct version of blackfriday
	return template.HTML(blackfriday.Run(changelog)), nil
}

// findProjectRoot returns the path to the project root directory
func findProjectRoot() string {
	// Try relative to working directory first
	possiblePaths := []string{
		".",
		"..",
		"../..",
		"../../..",
	}

	for _, path := range possiblePaths {
		if _, err := os.Stat(filepath.Join(path, "CHANGELOG.md")); err == nil {
			absPath, _ := filepath.Abs(path)
			return absPath
		}
	}

	// Default to current directory if not found
	absPath, _ := filepath.Abs(".")
	return absPath
}
