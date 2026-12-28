# Contributing

It is assumed that by contributing to this repository (or any repository under the [tarsgate github org](https://github.com/tarsgate/)) in the form of PullRequests, you grant the intellectual property of your contribution under the terms of the MIT licence. If you don't wish to comply with this policy, you can keep a fork in your github account.

## Guidelines

Please read our [Workflow guidelines](https://github.com/tarsgate/conventions/blob/master/docs/WorkflowGuidelines.md) before contributing.

## Release Management

If you have become a maintainer and you need to make a release, read on.

Start from a clean, up-to-date `master`. Install dependencies via `npm install` and run the release script with the desired version to bump to (without the `v` prefix). For example:

```bash
npm install
./scripts/release.sh 0.1.25
```

The script bumps the version in `package.json` and previews the release notes. At the prompt, press Ctrl+C to cancel and undo the bump, or press a key to approve. On approval, the script prepends the notes to `CHANGELOG.md`, commits the changelog and version bump together, tags that commit, and pushes both `master` and the tag.

After CI passes for the tag, the publish workflow verifies the version and changelog, creates the GitHub Release, and publishes the package to NPM.
