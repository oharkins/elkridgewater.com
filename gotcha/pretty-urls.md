# Pretty URLs and S3

Hugo pretty URLs write a directory: `public/services/index.html`. A file named `public/services` cannot sit beside that directory.

`static/services` and `static/contact` are excluded from the static mount for that reason. CI checks that `public/services` and `public/contact` are directories.

S3 and CloudFront do not use Hugo’s local server rules:

- `/services/` must resolve to `services/index.html`
- `/services` is a different key from `/services/`

The CloudFront function in `infra/site.yaml` rewrites `/services/` to `/services/index.html` and `/services` to `/services/index.html`. The extensionless stubs are still uploaded after each deploy so the bare keys exist even if a rewrite is removed later.

If a new page is added, update all of these together: content, menu, stub, mount exclude, and the CI loop.
