# API Testing via Browser (Robot Framework)

> Test REST APIs directly from a browser session using Robot Framework and the Browser library, inheriting cookies, authentication, and session state automatically.

## Overview

### What is this?

A ready-to-use Robot Framework test suite that demonstrates how to perform HTTP API testing through the Browser library's Playwright-powered network capabilities. Instead of sending requests from a standalone HTTP client, requests execute inside the browser page context using the native `fetch()` API — so they automatically share cookies, tokens, and CORS context with the loaded page.

### Why use this?

Traditional API testing tools (like `requests` or `curl`) operate outside the browser. This means you have to manually manage authentication tokens, cookies, and session state. With Browser library API testing, your HTTP requests run inside the same browser context as your UI tests, so they inherit all session data automatically. This is especially valuable when:

- APIs require browser-based authentication (OAuth flows, SSO, cookie-based sessions)
- You want to combine UI interactions with API calls in a single test
- You need to verify that specific network requests are triggered by user actions

### When to use this?

Use this workflow when you need to:

- Test REST APIs that share authentication with a web application
- Capture and validate network traffic triggered by UI interactions
- Verify API responses (status codes, headers, JSON bodies) in end-to-end tests
- Mock or intercept backend responses during UI testing

**Example use cases:**
- Validating that clicking a "Save" button sends the correct POST request payload
- Testing an API that requires browser cookies from a login flow
- Asserting that a page load triggers the expected sequence of API calls

---

## Quick Start

### Prerequisites

- Python 3.10+
- Node.js 18+ (required by Playwright)

### Installation

```bash
git clone https://github.com/leeroopedia/workflow-marketsquare-robotframework-browser-api-testing-via-browser.git
cd workflow-marketsquare-robotframework-browser-api-testing-via-browser
pip install -r requirements.txt
rfbrowser init
```

Or use the setup script:

```bash
python scripts/setup_environment.py
```

### Basic Usage

```bash
# Run all test suites
robot tests/

# Run a specific test suite
robot tests/01_http_requests.robot

# Run the minimal example
robot examples/minimal_api_test.robot

# Use the test runner script with options
python scripts/run_tests.py --suite 01_http_requests --loglevel DEBUG
```

---

## Project Structure

```
workflow-marketsquare-robotframework-browser-api-testing-via-browser/
├── README.md
├── requirements.txt
├── .gitignore
├── config/
│   └── browser_config.yaml        # Default browser and timeout settings
├── tests/
│   ├── 01_http_requests.robot     # Direct HTTP request tests (GET, POST, PUT, DELETE, PATCH)
│   ├── 02_network_traffic.robot   # Network capture and navigation monitoring tests
│   └── 03_response_validation.robot  # Advanced response validation tests
├── resources/
│   ├── keywords/
│   │   ├── api_testing.resource   # Reusable keywords for HTTP operations
│   │   └── network_traffic.resource  # Keywords for network interception
│   └── python/
│       ├── __init__.py
│       └── response_validator.py  # Python library for deep response inspection
├── examples/
│   ├── minimal_api_test.robot     # Simplest possible API test
│   └── network_capture_example.robot  # Async network capture pattern
└── scripts/
    ├── run_tests.py               # Test runner with CLI options
    └── setup_environment.py       # Environment setup script
```

**Why this structure?** Robot Framework projects conventionally separate test cases (`tests/`), reusable keywords (`resources/`), and examples. The numbered test files indicate execution order and increasing complexity. Python helper libraries live under `resources/python/` to keep custom logic close to the keywords that use it.

---

## Configuration

### Key Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `base_url` | Base URL prepended to relative request paths | `https://jsonplaceholder.typicode.com` |
| `headless` | Run browser in headless mode | `True` |
| `browser_type` | Browser engine: `chromium`, `firefox`, or `webkit` | `chromium` |
| `ignore_https_errors` | Skip HTTPS certificate validation | `False` |
| `timeout` | Default timeout for network operations | `10s` |

Configuration values are set in `config/browser_config.yaml` for reference and passed as arguments to the `Setup API Testing Context` keyword in each test suite.

---

## Detailed Usage

### Step-by-Step Guide

#### 1. Establish a Browser Context

Every API test starts by opening a browser and creating a context. The context holds cookies, authentication, and default headers.

```robotframework
Setup API Testing Context
...    base_url=https://api.example.com
...    headless=${True}
...    ignore_https_errors=${False}
```

For authenticated APIs, use the auth variant:

```robotframework
Setup API Context With Auth
...    base_url=https://api.example.com
...    username=admin
...    password=secret
```

#### 2. Send HTTP Requests

Use the provided keywords to send requests. The `HTTP` keyword from the Browser library executes `fetch()` inside the browser page.

```robotframework
${response}=    Send GET Request     /api/users
${response}=    Send POST Request    /api/users    {"name": "Alice"}
${response}=    Send PUT Request     /api/users/1  {"name": "Bob"}
${response}=    Send DELETE Request   /api/users/1
```

#### 3. Capture Network Traffic

Use the `Promise To` / `Wait For` pattern to capture requests triggered by user actions:

```robotframework
# Set up the listener BEFORE the triggering action
${promise}=    Promise To    Wait For Response    matcher=**/api/save    timeout=30s
# Trigger the action
Click    #save-button
# Collect the response
${response}=    Wait For    ${promise}
Should Be Equal As Integers    ${response.status}    200
```

#### 4. Validate Responses

Responses are returned as Robot Framework DotDict objects with `status`, `statusText`, `body`, `headers`, `ok`, and `url` fields.

```robotframework
Response Status Should Be       ${response}    200
Response Should Be OK           ${response}
Response Body Should Contain Key    ${response}    userId
Response Body Value Should Be   ${response}    title    Expected Title
```

### Advanced Options

- **Custom headers**: Pass a dictionary of headers to any request keyword
- **Glob patterns**: Use `**/api/*` style patterns for URL matching in Wait For keywords
- **RegExp matching**: Use `/pattern/flags` syntax for regex-based URL matching
- **JS predicates**: Use `response => response.status() === 200` for complex matching logic

---

## Development

### Running Tests

```bash
# All tests
python scripts/run_tests.py

# Specific suite
python scripts/run_tests.py --suite 01_http_requests

# With debug logging
python scripts/run_tests.py --loglevel DEBUG

# Direct robot command
robot --outputdir output tests/
```

### Adding New Tests

1. Create a new `.robot` file in `tests/`
2. Import the resource files you need from `resources/keywords/`
3. Use `Suite Setup` / `Suite Teardown` for browser lifecycle management
4. Follow the existing naming convention (`NN_description.robot`)

---

## References

- [Robot Framework Browser Library](https://github.com/MarketSquare/robotframework-browser) - Source project
- [Browser Library Keyword Documentation](https://marketsquare.github.io/robotframework-browser/Browser.html) - Full keyword reference
- [Playwright Network API](https://playwright.dev/docs/network) - Underlying network interception API
- [Robot Framework User Guide](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html)

---

## License

Apache License 2.0
