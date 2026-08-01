# System Audit Tool v1.0

A simple Linux System Audit Tool written in Bash.

## Features

- Displays system information
- Checks disk usage
- Checks RAM usage
- Displays CPU information
- Monitors CPU temperature
- Shows network information
- Lists running services
- Detects listening TCP ports
- Checks common critical ports (SSH, Telnet, MySQL)
- Generates an audit report

## Requirements

- Bash
- lm-sensors

Install sensors on Ubuntu:

```bash
sudo apt install lm-sensors
sudo sensors-detect
```

## Usage

Clone the repository:

```bash
git clone https://github.com/YOUR_USERNAME/System-audit-tool.git
```

Go into the project:

```bash
cd System-audit-tool
```

Make the script executable:

```bash
chmod +x audit.sh
```

Run it:

```bash
./audit.sh
```

## Output

The script creates:

```
audit_report.txt
```

containing the audit results.

## Project Status

Current version:

```
v1.0
```

## License

MIT License
