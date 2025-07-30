package views

import (
	"html/template"
	"io/fs"
	"path/filepath"
	"strings"
)

type TemplateLoader struct {
	pages, partials []string
}

func (t *TemplateLoader) Init() error {
	// Walk through the embedded filesystem to find pages and partials
	fs.WalkDir(FS, "pages", func(path string, d fs.DirEntry, err error) error {
		if err != nil {
			return err
		}

		if !d.IsDir() {
			t.pages = append(t.pages, "/"+path)
		}
		return nil
	})

	fs.WalkDir(FS, "partials", func(path string, d fs.DirEntry, err error) error {
		if err != nil {
			return err
		}

		if !d.IsDir() {
			t.partials = append(t.partials, "/"+path)
		}
		return nil
	})

	return nil
}

func (t *TemplateLoader) fileContents(name string) (string, error) {
	// Remove leading slash if present
	if strings.HasPrefix(name, "/") {
		name = name[1:]
	}

	data, err := FS.ReadFile(name)
	if err != nil {
		return "", err
	}

	return string(data), nil
}

func (t *TemplateLoader) Templates(funcs template.FuncMap) (map[string]*template.Template, error) {
	templates := make(map[string]*template.Template)

	templateData, err := t.fileContents("/layout/base.html")

	if err != nil {
		return nil, err
	}

	for _, partial := range t.partials {
		contents, err := t.fileContents(partial)

		if err != nil {
			return nil, err
		}

		templateData += contents
	}

	for _, page := range t.pages {
		pageData := templateData

		pageText, err := t.fileContents(page)

		if err != nil {
			return nil, err
		}

		pageData += pageText

		t, err := template.New(page).Funcs(funcs).Parse(pageData)

		if err != nil {
			return nil, err
		}

		templates[strings.TrimPrefix(filepath.ToSlash(page), "/pages/")] = t
	}

	return templates, nil
}
