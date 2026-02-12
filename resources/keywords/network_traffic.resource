*** Settings ***
Documentation       Keywords for intercepting, mocking, and monitoring network traffic
...                 using the Browser library's Playwright-based network capabilities.
Library             Browser
Library             Collections

*** Keywords ***
Capture Response For Navigation
    [Documentation]    Captures the HTTP response triggered by a page navigation.
    ...    Uses Promise To + Wait For pattern to ensure the response is caught
    ...    even if it arrives before the wait is set up synchronously.
    [Arguments]    ${url_pattern}    ${navigation_url}    ${timeout}=30s
    ${promise}=    Promise To    Wait For Response    matcher=${url_pattern}    timeout=${timeout}
    Go To    ${navigation_url}
    ${response}=    Wait For    ${promise}
    RETURN    ${response}

Wait For Navigation To Complete
    [Documentation]    Waits for the page to navigate to a URL matching the given pattern.
    ...    Blocks until the navigation is complete with the specified load state.
    [Arguments]    ${url_pattern}    ${wait_until}=load    ${timeout}=15s
    Wait For Navigation    ${url_pattern}    timeout=${timeout}    wait_until=${wait_until}

Verify Request Was Made
    [Documentation]    Waits for and captures a network request matching the given URL pattern.
    ...    Returns the request details for further assertion.
    [Arguments]    ${url_matcher}    ${timeout}=10s
    ${request}=    Wait For Request    matcher=${url_matcher}    timeout=${timeout}
    RETURN    ${request}

Verify Response Received
    [Documentation]    Waits for and captures a network response matching the given URL pattern.
    ...    Returns the full response object with status, headers, and body.
    [Arguments]    ${url_matcher}    ${timeout}=10s
    ${response}=    Wait For Response    matcher=${url_matcher}    timeout=${timeout}
    RETURN    ${response}

Capture Multiple Responses
    [Documentation]    Sets up promises to capture multiple network responses matching
    ...    different URL patterns, triggers an action, then waits for all.
    [Arguments]    ${matchers_list}    ${trigger_selector}    ${timeout}=30s
    @{promises}=    Create List
    FOR    ${matcher}    IN    @{matchers_list}
        ${promise}=    Promise To    Wait For Response    matcher=${matcher}    timeout=${timeout}
        Append To List    ${promises}    ${promise}
    END
    Click    ${trigger_selector}
    @{responses}=    Create List
    FOR    ${promise}    IN    @{promises}
        ${response}=    Wait For    ${promise}
        Append To List    ${responses}    ${response}
    END
    RETURN    ${responses}
