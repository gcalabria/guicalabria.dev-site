# guicalabria.dev-site

The website at <https://guicalabria.dev>. Every push to `main` is deployed by [Disco](https://disco.cloud), which runs on the server described in the private repository `gcalabria/guicalabria-dev`.

- `public/` is served as is. Put only public files there.
- `disco.json` tells Disco to serve `public/` as a static site.

## Rules

Disco has root-equivalent rights on the server, so this repository does too. `main` accepts changes only through pull requests that pass the `guard` check (`scripts/guard.sh`):

- no symlinks;
- `disco.json` stays exactly as it is: no `extraSwarmParams`, no `publishedPorts`, no other services;
- no Dockerfile.

Coding agents never get push or merge rights to this repository.

## Change the site

```sh
git switch -c my-change
# edit public/
./scripts/guard.sh
git commit -am "feat(site): ..." && git push -u origin my-change
gh pr create --fill
gh pr merge --squash
```

Disco deploys `main` a few seconds after the merge. To see the deployments and their status: `disco deploy:list --project guicalabria-dev-site-public`.
