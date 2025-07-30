package views

// Embed frontend templates into this package
import "embed"

//go:embed pages
//go:embed partials
//go:embed layout
var FS embed.FS
