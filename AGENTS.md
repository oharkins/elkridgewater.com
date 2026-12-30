# AGENTS.md

Public marketing site for **Elk Ridge Water Services**. Hugo builds static files. A push to `main` is what publishes the live site.

Read `history/` for what already changed and `gotcha/` before changing deploy, DNS, or pretty URLs.

## How the site works

Hugo **0.166.0+**. There is no theme. Layouts in this repo render the pages.

| URL | Source | Layout |
| --- | --- | --- |
| `/` | `content/_index.md` | `layouts/index.html` |
| `/services/` | `content/services.md` | `layouts/_default/single.html` |
| `/contact/` | `content/contact.md` | `layouts/_default/contact.html` |
| missing page | Hugo 404 | `layouts/404.html` |

Shared chrome:

- `layouts/_default/baseof.html` — skip link, header, main, footer
- `layouts/partials/head.html` — title, description, canonical, Open Graph, favicon, fingerprinted CSS
- `layouts/partials/header.html` — logo, main menu, phone link
- `layouts/partials/footer.html` — logo, tagline, contact params, footer menu

`hugo.toml` is the site config. `[params]` holds description, email, phone, phoneHref, location, Facebook URL, and tagline. Menus `main` and `footer` list Home, Services, and Contact. `disableKinds` turns off taxonomy, term, and RSS. Taxonomies are not part of this site.

Home copy is structured front matter: `hero`, `uses`, `fire`, `daylighting`, and `trust`. `layouts/index.html` renders those maps. Inner-page prose stays in the markdown body. Contact details on `/contact/` come from `site.Params`, not from the markdown.

CSS lives only in `assets/css/main.css`. `head.html` loads it with Hugo Pipes: `resources.Get`, minify, fingerprint. Images and the favicon live under `static/`.

Pretty URLs use a trailing slash. Hugo writes `public/services/index.html` and `public/contact/index.html`. The extensionless files `static/services` and `static/contact` are meta-refresh stubs. The static mount excludes those two names so a file cannot collide with the page directory.

## How deploy works

`.github/workflows/hugo-build-deploy-s3.yml` is the publish path.

1. A pull request against `main` installs Hugo `0.166.0` (`hugo_withdeploy`), runs `hugo --gc --minify`, and checks the pretty-URL output. It does not deploy.
2. A push to `main`, or **workflow_dispatch** on `main`, does the same build, then assumes `elkridgewater.com_Deployment_Role` with GitHub OIDC.
3. `hugo deploy --target production --invalidateCDN --maxDeletes -1` uploads `public/` to `s3://elkridgewater.com` in `us-west-2` and invalidates CloudFront.
4. The workflow uploads `static/services` and `static/contact` as bare S3 keys. `hugo deploy` would otherwise delete those keys, because they are not in `public/`.
5. The workflow invalidates `/services` and `/contact` for the CloudFront distribution ID in `hugo.toml`.

`public/` is generated. Do not commit it.

One-time AWS setup is local, not a GitHub Actions job:

```bash
./infra/setup.sh
```

That script uses hosted zone `Z00255081MZG0VX12GNJP`, keeps the existing `us-west-2` bucket, and applies the certificate, CloudFront distribution, DNS aliases, and deploy role from `infra/site.yaml`. The distribution ID and account ID are already in `hugo.toml` and the workflow. Running the script again updates the existing stack. A push to `main` publishes the site.

## Hugo rules

Follow the site that already exists.

- Keep the three public pages and the trailing-slash URLs `/`, `/services/`, and `/contact/`. Add a page only when the request asks for one, and then add its menu entries, content file, layout if needed, stub, mount exclude, and CI check together.
- Put phone, email, location, Facebook, tagline, and the default description in `hugo.toml` `[params]`. Templates read `site.Params`. Do not add a second copy of those contact strings in a layout.
- Put page copy in `content/`. Home sections stay in front matter maps that `layouts/index.html` already reads. Do not move that copy into the layout.
- Keep layouts hand-written. Do not add a theme, a CSS framework, or a second stylesheet.
- Load CSS through Hugo Pipes from `assets/css/main.css`. Do not link an unfingerprinted CSS file from `static/`.
- Ask before expanding CSS, adding example files, or adding instructional files. `AGENTS.md`, `history/`, and `gotcha/` are the agent notes for this repo.
- Keep `[markup.goldmark.renderer] unsafe = true` unless a change removes the reason it is on. The current markdown is ordinary prose and image links.
- Keep `disableKinds = ['taxonomy', 'term', 'rss']`.
- Keep the static mount exclude list in sync with every extensionless stub. A stub that Hugo copies into `public/` breaks the pretty-URL directory.
- Canonical page URLs end with `/`. Internal links in content use that form, as `/contact/` does now.
- `tel:` links use `safeURL`. Home hero actions already do this so the phone URL stays intact.
- Production builds set robots to `index, follow`. Non-production builds set `noindex, nofollow`. Leave that split in `head.html`.
- CI uses Hugo `0.166.0` with the `withdeploy` edition because `hugo deploy` is a separate edition. Local `hugo server` can use a newer 0.166+ build.
- Build with `hugo --gc --minify` before treating a change as ready. Confirm `public/index.html`, `public/services/index.html`, `public/contact/index.html`, `public/404.html`, and `public/favicon.png`.
- Stay with facts already on the site: bulk **non-potable** water, fire support, farm and ranch, construction, pools, dust control, daylighting trailer with or without an operator, licensed and insured, Viper-connected, registered for government contracts, Montana, and the contact details in `hugo.toml`. Do not invent rates, a service radius, response times, potable-water claims, or certifications.
- Water-truck copy stays non-potable. Do not describe household cisterns or drinking water as a service.

## Hosting rules

- Hosted zone ID is `Z00255081MZG0VX12GNJP`. Do not create another public zone for this domain.
- The zone already has mail records: MX `10 mail.postale.io.` and TXT `v=spf1 mx ~all`. Site DNS changes add the website aliases only.
- The bucket name is `elkridgewater.com` and the bucket region is `us-west-2`. `hugo.toml` deploy URL and the workflow region stay on that region.
- The ACM certificate for CloudFront is requested in `us-east-1`. That is why `infra/setup.sh` deploys the CloudFormation stack in `us-east-1` while the bucket stays in `us-west-2`.
- The bucket stays private. CloudFront reads it through origin access control. Do not turn on S3 website hosting or a public bucket policy.
- The deploy role trusts only `repo:oharkins@5509758/elkridgewater.com@1465692926:ref:refs/heads/main`. This repository uses GitHub's immutable OIDC subject. Pull requests build and do not receive AWS credentials.
- Do not commit AWS keys. GitHub Actions uses OIDC.
- `hugo.toml` uses CloudFront distribution `EI376F4DKH90S`. The workflow assumes `arn:aws:iam::860588163062:role/elkridgewater.com_Deployment_Role`. A push to `main` publishes the site.
- `maxDeletes = -1` means the bucket should contain this site only.

## Local commands

```bash
hugo server
hugo --gc --minify
```
