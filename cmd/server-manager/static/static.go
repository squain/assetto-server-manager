package static

// Embed frontend compiled assets into this package
import "embed"

//go:embed css
//go:embed js
//go:embed img
//go:embed favicon.ico
var FS embed.FS
