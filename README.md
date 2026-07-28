# httpget-helper

Small curl wrapper for quick endpoint checks. It keeps commands short, prints the response body to stdout, and writes a status and timing line to stderr so pipes stay clean.

## What it does

- Sends a request with curl and reports the HTTP status code.
- Prints total request time as `status=200 time=0.042s` on stderr.
- Reads defaults from `config/httpget.yml`; the file is JSON-compatible YAML and can be checked with Python's `json` module.
- Supports `--method`, `--data`, `--timeout`, `--user-agent`, `--no-follow`, and `--dry-run`.
- Exits with curl's status, so scripts can branch on network or HTTP failures.

## Usage

```sh
bin/httpget http://127.0.0.1:8080/health
bin/httpget --method POST --data 'name=audit' http://127.0.0.1:8080/items
bin/httpget --dry-run --timeout 3 http://127.0.0.1:8080/health
```

Example output:

```text
status=200 time=0.083s
```

Use `--dry-run` to inspect the generated curl command without opening a socket. This is the easiest way to verify a profile on a machine without network access.

## Config

`config/httpget.yml` holds `timeout`, `user_agent`, and `follow_redirects`. Pass `--config` to point at a different file, or set `HTTPGET_CONFIG` in the environment. Missing keys fall back to built-in defaults.

## Caveats

- Requires `curl`; the dry-run path does not.
- The config parser reads the flat JSON-compatible structure used here, not arbitrary YAML.
- Request bodies are passed on the command line, so keep secrets out of shell history.

## Tests

```sh
tests/run_tests.sh
```

The test suite checks config parsing, dry-run output, and option handling without making network calls.
