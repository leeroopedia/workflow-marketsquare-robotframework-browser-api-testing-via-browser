*** Settings ***
Documentation       Example demonstrating how to capture network traffic during
...                 page navigation using Promise To / Wait For patterns.
...                 Run with: robot examples/network_capture_example.robot
Library             Browser


*** Test Cases ***
Capture API Response During Navigation
    [Documentation]    Shows the async pattern: set up a promise before triggering
    ...    the action, then wait for the captured response.
    New Browser    chromium    headless=${True}
    New Context
    New Page
    # Step 1: Set up the promise BEFORE the action that triggers the request
    ${promise}=    Promise To    Wait For Response    matcher=**/posts/1    timeout=30s
    # Step 2: Trigger the navigation (which causes the HTTP request)
    Go To    https://jsonplaceholder.typicode.com/posts/1
    # Step 3: Wait for the promise to resolve with the captured response
    ${response}=    Wait For    ${promise}
    # Step 4: Validate the captured response
    Should Be Equal As Integers    ${response.status}    200
    Should Be True    ${response.ok}
    Log    Response URL: ${response.url}
    Close Browser    ALL
