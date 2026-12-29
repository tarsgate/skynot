import createPreset from 'conventional-changelog-conventionalcommits';

const preset = createPreset({
  types: [
    { type: 'feat', section: 'Features' },
    { type: 'fix', section: 'Bug Fixes' },
    { type: 'UX', section: 'Improvements' },
    { type: 'perf', section: 'Performance Optimizations' },
    { type: 'docs', section: 'Documentation Updates' },
    { type: 'chore', section: 'Miscellaneous/infrastructure tasks' },
    { type: 'test', section: 'Test Coverage' },
    { type: 'CI', section: 'CI Changes' },
    { type: 'revert', section: 'Reverts' },
    { type: 'refactor', section: 'Internal Changes' },
    { type: 'BREAKING', section: 'BREAKING CHANGES' }
  ]
});

// The tagged release commit marks the boundary; it isn't an entry in its own notes.
const { transform } = preset.writer;
preset.writer.transform = (commit, context) =>
  commit.version && commit.header === `chore: release v${commit.version}`
    ? undefined
    : transform(commit, context);

export default preset;
