"""Preflight the complete generated-file set before replacing any output."""
from pathlib import Path


def normalized_lines(raw):
    # Match the standalone synchronizers' previous universal-newline reads.
    # Generated writes stay UTF-8/LF; equivalent existing CRLF is left intact.
    return raw.replace(b'\r\n', b'\n').replace(b'\r', b'\n')


class OutputPlan:
    def __init__(self, project, fail):
        self.project = Path(project).resolve()
        self.fail = fail
        self.files = {}
        self.collections = []

    def add_file(self, relative, code, header):
        relative = Path(relative)
        path = self.project / relative
        if relative.is_absolute() or '..' in relative.parts or path in self.files:
            self.fail(str(relative), 'invalid or duplicate generated output path')
        if not header or not code.startswith(header):
            self.fail(str(relative), 'generated output needs its ownership header')
        self.files[path] = (code.encode('utf-8'), header.encode('utf-8'))

    def add_events(self, relative, outputs, header):
        directory = self.project / relative
        self.collections.append((directory, header.encode('utf-8')))
        for name, code in outputs.items():
            if Path(name).name != name or not name.endswith('.nut'):
                self.fail(name, 'generated event filename must be a flat .nut path')
            self.add_file(Path(relative) / name, code, header)

    def _contained(self, path):
        # A regular file in a late output's parent chain is a predictable
        # refusal, rather than a write-time failure after earlier replacements.
        for parent in path.parents:
            if parent.exists() and not parent.is_dir():
                self.fail(str(parent), 'generated output parent is not a directory')
            if parent == self.project:
                break
        # Equality also rejects symlink/junction ancestors within the project.
        if path.resolve() != path or path.is_symlink() or not path.is_relative_to(self.project):
            self.fail(str(path), 'generated output must stay inside the project without links')

    def synchronize(self, check=False, *, compiler='compile_content.py'):
        changed, stale = [], []
        for directory, header in self.collections:
            self._contained(directory)
            if directory.exists() and not directory.is_dir():
                self.fail(str(directory), 'generated output directory is not a directory')
            for path in sorted(directory.glob('*.nut')):
                self._contained(path)
                if not normalized_lines(path.read_bytes()).startswith(normalized_lines(header)):
                    self.fail(str(path), 'output directory contains an unmanaged file; keep manual code in custom/')
                if path not in self.files:
                    stale.append(path)
        for path, (code, header) in self.files.items():
            self._contained(path)
            previous = path.read_bytes() if path.exists() else None
            if previous is not None and not normalized_lines(previous).startswith(normalized_lines(header)):
                self.fail(str(path), 'refusing to overwrite unmanaged generated output')
            if previous is None or normalized_lines(previous) != normalized_lines(code):
                changed.append(path)
        # No directories, temporary files, replacements or deletions precede
        # the complete ownership/containment check, including stale events.
        if check:
            if changed or stale:
                names = sorted(p.relative_to(self.project).as_posix() for p in changed + stale)
                self.fail(str(self.project), f'generated output is stale; run {compiler}: ' + ', '.join(names))
            return
        for path in changed:
            temporary = path.with_suffix(path.suffix + '.tmp')
            self._contained(temporary)
            if temporary.exists():
                self.fail(str(temporary), 'temporary generated output already exists')
        for path in changed:
            path.parent.mkdir(parents=True, exist_ok=True)
            temporary = path.with_suffix(path.suffix + '.tmp')
            temporary.write_bytes(self.files[path][0])
            temporary.replace(path)
        for path in stale:
            path.unlink()
