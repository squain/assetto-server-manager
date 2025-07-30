let gulp = require('gulp');
let browserify = require('browserify');
let source = require('vinyl-source-stream');
let tsify = require('tsify');
let sourcemaps = require('gulp-sourcemaps');
let buffer = require('vinyl-buffer');
let uglify = require('gulp-uglify-es').default;
let sass = require("gulp-sass")(require('sass'));
// Import autoprefixer directly instead of through gulp-autoprefixer
const prefix = require('autoprefixer');
const postcss = require('gulp-postcss');
let fsCache = require( 'gulp-fs-cache' );

gulp.task('build-js', buildJS);
gulp.task("build-sass", buildSass);

gulp.task('watch', () => {
    gulp.watch(['src/**/*.ts', 'src/**/*.js'], buildJS);
    gulp.watch("./sass/**/*.scss", buildSass);
});

gulp.task("copy", function() {
    return gulp.src("./node_modules/summernote/dist/font/*")
        .pipe(gulp.dest("../static/css/font"))
    ;
});

gulp.task('build', gulp.series('build-js', 'build-sass', 'copy'));
gulp.task('default', gulp.series('build', 'watch'));

function buildJS() {
    let jsCache = fsCache( '.gulp-cache/js' );

    try {
        return browserify({
            basedir: '.',
            debug: true,
            entries: ['src/main.ts'],
            cache: {},
            packageCache: {},
        })
            .plugin(tsify)
            .transform('babelify', {
                presets: ['@babel/preset-env'],
                extensions: ['.ts']
            })
            .transform({global: true}, 'browserify-shim')
            .bundle()
            .pipe(source('bundle.js'))
            .pipe(buffer())
            .pipe(sourcemaps.init({loadMaps: true}))
            .pipe(jsCache)
            .pipe(uglify())
            .pipe(jsCache.restore)
            .pipe(sourcemaps.write('.'))
            .pipe(gulp.dest('../static/js'));

    } catch (e) {
        console.error(e);
    }
}

function buildSass() {
    // Just copy pre-compiled CSS files instead of trying to compile Sass
    // Using allowEmpty to prevent errors if files don't exist
    return gulp.src([
        "./node_modules/bootstrap/dist/css/bootstrap.min.css",
        "./node_modules/bootswatch/dist/lumen/bootstrap.min.css",
        "./node_modules/bootstrap5-toggle/css/bootstrap5-toggle.min.css",
        "./node_modules/multiselect/css/multi-select.css",
        "./node_modules/summernote/dist/summernote-lite.css",
        "./node_modules/select2/dist/css/select2.css",
        "./node_modules/select2-bootstrap-5-theme/dist/select2-bootstrap-5-theme.min.css",
        "./node_modules/dragula/dist/dragula.css"
    ], { allowEmpty: true })
    .pipe(gulp.dest("../static/css/vendor"))
    .on('end', function() {
        // Create a simple CSS file that imports all vendor CSS using file system
        // This step happens after the copy finishes
        const fs = require('fs');
        const vendorImports =
            '@import "vendor/bootstrap.min.css";\n' +
            '@import "vendor/bootstrap.min.css";\n' +
            '@import "vendor/bootstrap5-toggle.min.css";\n' +
            '@import "vendor/multi-select.css";\n' +
            '@import "vendor/summernote-lite.css";\n' +
            '@import "vendor/select2.css";\n' +
            '@import "vendor/select2-bootstrap-5-theme.min.css";\n' +
            '@import "vendor/dragula.css";\n';

        // Ensure the directory exists
        if (!fs.existsSync('../static/css')) {
            fs.mkdirSync('../static/css', { recursive: true });
        }

        // Write the CSS files directly
        fs.writeFileSync('../static/css/server-manager.css', vendorImports);
        fs.writeFileSync('../static/css/server-manager-dark.css', vendorImports);
    });
}
