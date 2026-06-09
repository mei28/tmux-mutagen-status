# tmux-mutagen-status

Tmux plugin that displays [Mutagen](https://mutagen.io/) sync and forward session status in the status bar.

## Features

- Real-time sync session status (synced / syncing / paused / error)
- Forward session status
- Configurable icons and colors
- File-based cache to avoid excessive `mutagen` calls
- Works with TPM and Nix home-manager

## Installation

### With [TPM](https://github.com/tmux-plugins/tpm)

Add to your `.tmux.conf`:

```tmux
set -g @plugin 'mei28/tmux-mutagen-status'
```

Then press `prefix + I` to install.

### With Nix home-manager

```nix
tmux-mutagen-status = pkgs.tmuxPlugins.mkTmuxPlugin {
  pluginName = "mutagen-status";
  version = "0.1.0";
  src = pkgs.fetchFromGitHub {
    owner = "mei28";
    repo = "tmux-mutagen-status";
    rev = "main";
    sha256 = ""; # nix-prefetch-url --unpack
  };
};
```

### Manual

```bash
git clone https://github.com/mei28/tmux-mutagen-status ~/.tmux/plugins/tmux-mutagen-status
```

Add to `.tmux.conf`:

```tmux
run-shell ~/.tmux/plugins/tmux-mutagen-status/mutagen-status.tmux
```

## Usage

Add format strings to your `status-right` or `status-left`:

```tmux
set -g status-right "#{mutagen_status} | %H:%M"
```

### Available format strings

| Format String | Description |
|---|---|
| `#{mutagen_status}` | Combined sync + forward status |
| `#{mutagen_sync_status}` | Sync sessions only |
| `#{mutagen_forward_status}` | Forward sessions only |

### Status icons

| Icon | Meaning |
|---|---|
| ✓ | All sessions synced (watching for changes) |
| ⟳ | Syncing (scanning / staging / transitioning) |
| ⏸ | Paused |
| ✗ | Error or halted |
| ⇄ | Forward sessions connected |

## Configuration

All options are set via tmux options with the `@mutagen_status_` prefix.

### Icons

```tmux
set -g @mutagen_status_icon_synced "✓"
set -g @mutagen_status_icon_syncing "⟳"
set -g @mutagen_status_icon_paused "⏸"
set -g @mutagen_status_icon_error "✗"
set -g @mutagen_status_icon_forward "⇄"
```

### Colors

```tmux
set -g @mutagen_status_color_synced "#[fg=green]"
set -g @mutagen_status_color_syncing "#[fg=yellow]"
set -g @mutagen_status_color_error "#[fg=red]"
set -g @mutagen_status_color_paused "#[fg=grey]"
```

### Display

```tmux
# Show session count when multiple sessions exist (default: yes)
set -g @mutagen_status_show_count "yes"

# Show per-session breakdown instead of aggregate (default: no)
set -g @mutagen_status_show_detail "no"
```

### Cache

```tmux
# Cache duration in seconds (default: 5)
set -g @mutagen_status_cache_seconds "5"
```

### Mutagen command

```tmux
# Custom mutagen binary path (useful for Nix or custom installs)
set -g @mutagen_status_mutagen_cmd "mutagen"
```

## Requirements

- tmux >= 2.1
- [Mutagen](https://mutagen.io/) installed and running

## License

[MIT](LICENSE)
