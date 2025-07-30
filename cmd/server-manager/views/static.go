package views

// Embed frontend templates into this package
import "embed"

//go:embed *.html *.tmpl *.tpl pages/* partials/* layout/*
var FS embed.FS
