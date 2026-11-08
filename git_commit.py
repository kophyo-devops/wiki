import os
import subprocess
import sys

def run(command, capture=False):
    if capture:
        result = subprocess.run(
            command,
            shell=True,
            text=True,
            capture_output=True
        )

        if result.returncode != 0:
            print(result.stderr)
            sys.exit(result.returncode)

        return result.stdout.strip()

    result = subprocess.run(command, shell=True)

    if result.returncode != 0:
        sys.exit(result.returncode)


def detect_commit_type(files):
    """
    Decide commit prefix based on changed files.
    """

    lower_files = [f.lower() for f in files]

    # Documentation
    if all(
        f.endswith((".md", ".txt", ".rst"))
        for f in lower_files
    ):
        return "docs"

    # Config / Infrastructure
    config_keywords = [
        "docker",
        "compose",
        "nginx",
        "haproxy",
        "patroni",
        "postgresql",
        "postgres",
        "etcd",
        "ansible",
        "terraform",
        "cloudflare",
        ".yaml",
        ".yml",
        ".conf",
        ".ini",
        ".env",
        "systemd",
        "service"
    ]

    if any(
        keyword in f
        for f in lower_files
        for keyword in config_keywords
    ):
        return "config"

    # Tests
    if any(
        "test" in f
        or "tests" in f
        for f in lower_files
    ):
        return "test"

    # Dependency files
    dependency_files = [
        "requirements.txt",
        "package.json",
        "package-lock.json",
        "poetry.lock",
        "pyproject.toml"
    ]

    if any(
        os.path.basename(f) in dependency_files
        for f in lower_files
    ):
        return "chore"

    # Default
    return "update"


def clean_filename(filename):
    """
    Convert filename into readable text.
    """

    # Handle rename:
    # old.md -> new.md
    if " -> " in filename:
        filename = filename.split(" -> ")[-1]

    filename = filename.replace("\\", "/")

    name = os.path.basename(filename)

    name = os.path.splitext(name)[0]

    name = name.replace("_", " ")
    name = name.replace("-", " ")

    return name.strip()


def build_commit_message(status_output):
    added = []
    modified = []
    deleted = []
    renamed = []

    all_files = []

    for line in status_output.splitlines():
        status = line[:2]
        filename = line[3:].strip()

        all_files.append(filename)

        readable_name = clean_filename(filename)

        if status == "??" or "A" in status:
            added.append(readable_name)

        elif "D" in status:
            deleted.append(readable_name)

        elif "R" in status:
            renamed.append(readable_name)

        elif "M" in status:
            modified.append(readable_name)

    commit_type = detect_commit_type(all_files)

    parts = []

    if added:
        if len(added) == 1:
            parts.append(f"add {added[0]}")
        else:
            parts.append(
                "add " + ", ".join(added[:3])
            )

    if modified:
        if len(modified) == 1:
            parts.append(f"update {modified[0]}")
        else:
            parts.append(
                "update " + ", ".join(modified[:3])
            )

    if deleted:
        if len(deleted) == 1:
            parts.append(f"remove {deleted[0]}")
        else:
            parts.append(
                "remove " + ", ".join(deleted[:3])
            )

    if renamed:
        if len(renamed) == 1:
            parts.append(f"rename {renamed[0]}")
        else:
            parts.append(
                "rename " + ", ".join(renamed[:3])
            )

    message_body = " and ".join(parts)

    # Prevent extremely long commit messages
    if len(message_body) > 100:
        total_files = len(all_files)

        if added and modified:
            message_body = f"update documentation and configuration files ({total_files} files)"

        elif added:
            message_body = f"add {len(added)} new files"

        elif modified:
            message_body = f"update {len(modified)} files"

        elif deleted:
            message_body = f"remove {len(deleted)} files"

        else:
            message_body = f"update {total_files} files"

    return f"{commit_type}: {message_body}"


# -----------------------------------------
# Main
# -----------------------------------------

print("Checking Git status...\n")

status = run(
    "git status --short",
    capture=True
)

if not status:
    print("No changes detected.")
    print("Nothing to commit.")
    sys.exit(0)


print("Changes detected:")
print("-" * 50)
print(status)
print("-" * 50)


commit_message = build_commit_message(status)

print("\nGenerated commit message:")
print(f"\n  {commit_message}\n")


# Stage changes
print("Running git add...")
run("git add .")


# Commit
print("Creating commit...")

subprocess.run(
    [
        "git",
        "commit",
        "-m",
        commit_message
    ],
    check=True
)


# Push
print("\nPushing to origin/main...")
run("git push origin main")


print("\nDone.")
print(f"Commit: {commit_message}")