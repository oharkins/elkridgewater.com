# Hugo withdeploy edition

Since Hugo 0.137, `hugo deploy` ships in the `withdeploy` edition. The extended edition is not the CI binary.

The workflow downloads `hugo_withdeploy_0.166.0_Linux-64bit.tar.gz`. A local build can use another 0.166+ edition. A local deploy needs `withdeploy`.

`public/`, `resources/_gen/`, and `.hugo_build.lock` stay out of git. Downloaded `hugo_*.tar.gz` files are ignored too.
