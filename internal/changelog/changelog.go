package changelog

import (
	"embed"
	"html/template"

	"github.com/russross/blackfriday"
)

// Embed changelog file
//
//go:embed ../../CHANGELOG.md
var FS embed.FS

func LoadChangelog() (template.HTML, error) {
	changelog, err := FS.ReadFile("../../CHANGELOG.md")

	if err != nil {
		return "", err
	}

	return template.HTML(blackfriday.Run(changelog)), nil
}
