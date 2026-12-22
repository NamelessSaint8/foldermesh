"""Apply the Foldermesh per-file CodeScene policy to the checked-out candidate."""

import json
import os
from pathlib import Path, PurePosixPath
import subprocess
import sys
from tempfile import TemporaryDirectory

SOURCE_ROOTS = ("crates/", "platform/", ".github/scripts/", "tools/")
SOURCE_SUFFIXES = {".rs", ".swift", ".kt", ".kts", ".java", ".py"}
EXCLUDED_PARTS = {"build", "generated", "vendor", "target", "code-health-fixtures"}


def git(*arguments):
    return subprocess.check_output(["git", *arguments])


def require(condition, message):
    if not condition:
        raise ValueError(message)


def is_source(path):
    name = PurePosixPath(path)
    return (
        path.startswith(SOURCE_ROOTS)
        and name.suffix in SOURCE_SUFFIXES
        and EXCLUDED_PARTS.isdisjoint(name.parts[:-1])
    )


def changed_sources(base, head):
    records = git("diff", "--name-status", "-z", "--find-renames", base, head, "--")
    fields = iter(os.fsdecode(field) for field in records.split(b"\0")[:-1])
    for status in fields:
        old_path = next(fields)
        path = next(fields) if status.startswith("R") else old_path
        if status == "D" or not is_source(path):
            continue
        yield status, path, None if status == "A" else old_path


def cs(*arguments, source=None):
    result = subprocess.run(["cs", *arguments], input=source, capture_output=True, check=False)
    require(result.returncode == 0, f"CodeScene {arguments[0]} failed (exit {result.returncode})")
    return json.loads(result.stdout)


def validate_delta(base, head, paths):
    if not paths:
        return
    with TemporaryDirectory() as directory:
        file_list = Path(directory) / "source-paths"
        file_list.write_bytes(b"\0".join(map(os.fsencode, paths)) + b"\0")
        output = cs("delta", "--output-format", "json", "--include-metadata", "--null",
                    "--file-list", str(file_list), base, head)
    metadata = output["metadata"]
    analyzed = {metadata["checked-file-count"], metadata["code-health-eligible-file-count"]}
    require(analyzed == {len(paths)}, f"CodeScene did not analyze all {len(paths)} expected delta files")
    require(metadata["status"] == "no-issues-found", "CodeScene delta reported findings or a failed quality gate")
    require(output["results"] == [], "CodeScene delta reported findings")


def review_score(path, contents):
    review = cs("review", "--output-format", "json", "--file-name", path, source=contents)
    if isinstance(review, list) and len(review) == 1:
        review = review[0]
    score = float(review["score"])
    require(1 <= score <= 10, f"{path}: missing or invalid CodeScene score")
    return score


def previous_floor(base, path, old_path):
    if old_path is None or not is_source(old_path):
        return 9.5
    return max(9.0, review_score(path, git("show", f"{base}:{old_path}")))


def validate_rules(base, head):
    require(git("rev-parse", "HEAD") == git("rev-parse", head), "Check out the candidate before comparing under its rules")
    require(cs("rules-config", "validate", "--format", "json")["status"] == "ok", "Invalid CodeScene rules")


def validate_score(base, head, path, old_path):
    candidate = review_score(path, git("show", f"{head}:{path}"))
    minimum = previous_floor(base, path, old_path)
    print(f"{path!r}: {candidate:.2f} (required {minimum:.2f})")
    require(candidate >= minimum, f"{path}: Code Health is below its required score")


def main(base, head):
    validate_rules(base, head)
    changes = list(changed_sources(base, head))
    if not changes:
        print("No added, modified, or renamed supported handwritten app source files")
        return
    require(os.environ.get("CS_ACCESS_TOKEN"), "Configure CS_ACCESS_TOKEN for trusted branches. Forks require a maintainer-reviewed branch.")
    for _, path, old_path in changes:
        validate_score(base, head, path, old_path)
    # An exact rename has no content delta. Both versions were reviewed under the destination rules.
    validate_delta(base, head, [path for status, path, _ in changes if status != "R100"])


if __name__ == "__main__":
    try:
        main(*sys.argv[1:])
    except (OSError, ValueError, TypeError, KeyError, subprocess.CalledProcessError) as error:
        sys.exit(f"Code Health check failed: {error}")
