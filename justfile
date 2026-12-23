default:
    just --list

[doc('Build and open the app')]
run: bundle
    open build/Clotwork.app

test:
    blood test

[doc('Build build/Clotwork.app')]
bundle:
    scripts/bundle.sh

[doc('A minute lasts a second: see a whole cycle in a few minutes')]
rehearse: bundle
    build/Clotwork.app/Contents/MacOS/clotwork --rehearse --start

[doc('Redraw the app icon with the shader')]
icon:
    scripts/icon.sh

[doc('Record the README video and stills into build/film')]
film: bundle
    scripts/film.sh

[doc('Bump the version, update the changelog, tag and push (patch, minor or major)')]
tag bump="":
    scripts/tag.sh {{ bump }}
