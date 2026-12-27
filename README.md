<img src="static/img/mark.svg" width="72" alt="AIAIOWE logo">

# aiaiowe.uk

Source for [aiaiowe.uk](https://aiaiowe.uk): a static site with no JavaScript, no cookies and no third-party requests.

## How it is built

1. `scripts/install-hugo.sh` installs the Hugo release pinned in `scripts/hugo.lock`, and refuses it if its SHA-256 doesn't match.
2. `scripts/repro-check.sh` builds the site twice in clean directories and fails if the outputs differ by a single byte.
3. `scripts/build.sh` also fails if any page contains a `<script>` tag, an inline style or a remote resource.
4. `scripts/manifest.sh` writes `/.well-known/site-manifest.json`, which records the commit, the Hugo version and the SHA-256 of every file.
5. On `main`, [`deploy.yml`](.github/workflows/deploy.yml) builds the site and signs the manifest with Sigstore (keyless, logged in Rekor). It adds a SLSA provenance attestation, uploads the site to S3 through OIDC (no stored AWS keys), and then checks every live file against the manifest.

## Check the live site yourself

You need `curl` and [`cosign`](https://docs.sigstore.dev/cosign/system_config/installation/) v2 or later.

```sh
scripts/verify-site.sh https://aiaiowe.uk
```

The script checks two things:

* The manifest was signed by `deploy.yml` on `main` of this repository.
* Every file the site serves matches the manifest's hashes.

It also prints the commit the site was built from. To rebuild that commit and compare it yourself:

```sh
git checkout <commit>
scripts/install-hugo.sh bin && HUGO=bin/hugo HUGO_SITE_COMMIT=<commit> scripts/build.sh public
HUGO=bin/hugo HUGO_SITE_COMMIT=<commit> scripts/manifest.sh public
diff public/.well-known/site-manifest.json <(curl -s https://aiaiowe.uk/.well-known/site-manifest.json)
```

## What this proves, and what it doesn't

It proves:

* The bytes you received are the bytes this workflow built from a public commit.
* Neither the CDN nor anyone else changed them in between.

It doesn't prove:

* That the commit's content is true or approved. That rests on who can merge to `main`.
* That the GitHub Actions runner wasn't compromised.
* That the content was delivered before the manifest changed. The check is only as fresh as the moment you run it.

## Security

Report vulnerabilities privately through [GitHub security advisories](https://github.com/aiaiowe/site/security/advisories/new). See also [`/.well-known/security.txt`](static/.well-known/security.txt).
