package static

// Embed frontend compiled assets into this package
import "embed"

//go:embed *.js *.css *.png *.jpg *.gif *.svg *.ico *.webp *.woff *.woff2 *.ttf *.eot
//go:embed css/* img/* js/* font/*
var FS embed.FS
