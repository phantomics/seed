# The packed Common Lisp grammar for CodeMirror

`codemirror-lang-lisp-0.1.0.tgz` is the Common Lisp language package the
CodeMirror interface installs as `@codemirror/lang-lisp`
(`../package.json`). It is kept here, packed, because the package is not
published on npm, and so that the interface builds without its source.

It was built from the `llezer` repository,
<https://github.com/phantomics/llezer>, at commit `a957b97` ("include
src/props.js"), and is reproduced byte for byte by the steps below
(SHA-256 `719092198cd2370e6d061c6bb5a90e5da0198b37810e507eb8b278fb2e883e5a`).

## Rebuilding it

`llezer` keeps no lock file, so its build tools resolve when they are
installed; the reproduction was made with rollup 2.80.0,
@lezer/generator 1.8.1, rollup-plugin-ts 3.4.5 and TypeScript 4.9.5, under
Node 20. In a clone of `llezer`, at the commit above:

```sh
npm install --ignore-scripts
npx rollup -c                       # writes dist/

# Pack the files the package holds: not npm pack, which would also pack
# build/ and webpack.config.js, since the package names no "files".
mkdir -p pack/package/dist
cp LICENSE README.md package.json pack/package/
cp dist/index.cjs dist/index.d.cts dist/index.d.ts dist/index.js pack/package/dist/
cd pack
LC_ALL=C tar --format=gnu --sort=name --mtime='2000-01-01 00:00:00 UTC' \
    --owner=0 --group=0 --numeric-owner --mode='u+rwX,go+rX,go-w' \
    -cf - package | gzip -n > codemirror-lang-lisp-0.1.0.tgz
```

The tar options fix the entries' order, dates, owners and modes, and
`gzip -n` leaves out the name and date of the file, so that the same
files give the same bytes.

## Replacing it

The interface's `package-lock.json` records the tarball's SHA-512
digest. After replacing the tarball with a new build, run `npm install`
in `..` to record the new digest, then rebuild the interface's bundle, and
`ext.js` with the portal's `:ext-js` provision.
