# Contact details

Phone, phone link, email, location, Facebook URL, and tagline live in `hugo.toml` `[params]`.

`layouts/partials/header.html`, `layouts/partials/footer.html`, and `layouts/_default/contact.html` read those params. Changing the number or email in a template, or only in page markdown, leaves the other surfaces stale.

The home hero primary button currently repeats the phone label and `tel:` URL in `content/_index.md`. If the phone number changes, update `[params]` and that hero action together.
