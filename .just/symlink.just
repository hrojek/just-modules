set shell := ["bash", "-c"]

linkable_files := "justfile .gitignore"
template_dir   := ".."

# Convert symlinks back into real files (e.g., 'just symlink unlink justfile')
unlink +files=linkable_files:
  @for f in {{files}}; do \
    if [ -L "$f" ]; then \
      target=$(readlink "$f"); \
      cp --remove-destination "$target" "$f"; \
      >&2 echo "Unlinked: $f is now a regular file."; \
    elif [ -f "$f" ]; then \
      >&2 echo "Skipping: $f is already a regular file."; \
    else \
      >&2 echo "Warning: $f does not exist. Skipping."; \
    fi; \
  done

# Attempt to link, allowing failures with warnings (e.g., 'just symlink relink justfile')
relink +files=linkable_files:
    @for f in {{files}}; do \
        if [ -e "{{template_dir}}/$f" ]; then \
            ln -sf "{{template_dir}}/$f" "$f" || >&2 echo "Warning: Could not link $f"; \
            >&2 echo "Relinked: $f"; \
        else \
            >&2 echo "Warning: Template for $f does not exist at {{template_dir}}/"; \
        fi; \
    done

