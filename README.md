# sysinfo

A lightweight Bash utility that prints useful Linux system information in a readable format. It is designed for Linux users, students, and system administrators who want a quick overview without installing a large monitoring suite.

## Features

- Hostname, distribution, kernel, architecture, and uptime
- CPU model and available logical CPU count
- Memory usage based on Linux's `MemAvailable` metric
- Root filesystem usage
- IP addresses
- Detected package manager(s)
- Optional graphics-card detection when `lspci` is installed
- Color output in interactive terminals, with a no-color option
- Help and version flags

## Requirements

- Linux
- Bash 4 or newer
- Standard Linux utilities: `hostname`, `uname`, `awk`, `sed`, `df`, `getconf`
- Optional: `lspci` (provided by `pciutils`) for graphics-card details

No root privileges are required. Missing optional utilities are handled gracefully.

## Quick start

Clone the repository:

```bash
git clone https://github.com/kinshukdubey03-crypto/sysinfo.git
cd sysinfo
```

Run it:

```bash
chmod +x sysinfo.sh
./sysinfo.sh
```

If you prefer not to change file permissions:

```bash
bash sysinfo.sh
```

## Usage

```text
./sysinfo.sh [OPTIONS]

Options:
  -h, --help       Show help
  -v, --version    Show version
      --no-color   Disable colored output
```

For scripts, logs, or redirected output, color is disabled automatically. You can also set the conventional `NO_COLOR` environment variable.

## Example output

Values depend on the machine where the script is run.

```text
========================================
  LINUX SYSTEM INFORMATION
========================================

── System ──
  Hostname:       workstation
  Operating System: Example Linux
  Kernel:         Linux 6.x
  Architecture:   x86_64
  Uptime:         2 hours, 15 minutes

── Hardware ──
  CPU:            Example CPU
  CPU Cores:      8
  Memory:         3.2 GiB used / 16.0 GiB total
  Graphics:       Example graphics controller

── Storage & Network ──
  Root Disk:      40G used / 100G total (40%)
  IP Address:     192.168.1.20
  Package Manager: pacman

Information collected without requiring root privileges.
```

The example is illustrative, not a benchmark or a promise about particular hardware.

## Testing

Run the basic checks:

```bash
bash -n sysinfo.sh
./sysinfo.sh --help
./sysinfo.sh --version
./sysinfo.sh --no-color
```

If ShellCheck is available:

```bash
shellcheck sysinfo.sh
```

## Limitations

- This is a snapshot, not a live monitor.
- GPU details depend on `lspci` and may be absent in minimal environments.
- IP address output depends on the host's network configuration.
- Some hardware details vary between Linux distributions and virtual machines.

## Contributing

Bug reports and pull requests are welcome. Keep the script dependency-light, avoid requiring root, and test changes with `bash -n` before submitting.

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).
