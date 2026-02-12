*** Settings ***
Documentation       Reusable keywords for API testing via the Browser library.
...                 These keywords wrap common HTTP operations, network traffic
...                 interception, and response validation patterns.
Library             Browser
Library             Collections
Library             String

*** Keywords ***
Setup API Testing Context
    [Documentation]    Opens a browser and creates a context configured for API testing.
    ...    Sets baseURL, default headers, and optional HTTPS error handling.
    [Arguments]    ${base_url}    ${headless}=${True}    ${ignore_https_errors}=${False}
    ...    ${extra_headers}=${None}    ${browser_type}=chromium
    New Browser    browser=${browser_type}    headless=${headless}
    IF    $extra_headers is not None
        New Context
        ...    baseURL=${base_url}
        ...    ignoreHTTPSErrors=${ignore_https_errors}
        ...    extraHTTPHeaders=${extra_headers}
    ELSE
        New Context
        ...    baseURL=${base_url}
        ...    ignoreHTTPSErrors=${ignore_https_errors}
    END
    New Page

Setup API Context With Auth
    [Documentation]    Opens a browser context with HTTP basic authentication for API testing.
    [Arguments]    ${base_url}    ${username}    ${password}    ${headless}=${True}
    &{credentials}=    Create Dictionary    username=${username}    password=${password}
    New Browser    browser=chromium    headless=${headless}
    New Context
    ...    baseURL=${base_url}
    ...    httpCredentials=${credentials}
    ...    ignoreHTTPSErrors=${True}
    New Page

Teardown API Testing Context
    [Documentation]    Closes all browsers opened during the test.
    Close Browser    ALL

Send GET Request
    [Documentation]    Sends a GET request and returns the response.
    ...    URL can be absolute or relative to the context's baseURL.
    [Arguments]    ${url}    ${headers}=${None}
    IF    $headers is not None
        ${response}=    HTTP    ${url}    method=GET    headers=${headers}
    ELSE
        ${response}=    HTTP    ${url}    method=GET
    END
    RETURN    ${response}

Send POST Request
    [Documentation]    Sends a POST request with a JSON body and returns the response.
    [Arguments]    ${url}    ${body}    ${headers}=${None}
    IF    $headers is not None
        ${response}=    HTTP    ${url}    method=POST    body=${body}    headers=${headers}
    ELSE
        ${response}=    HTTP    ${url}    method=POST    body=${body}
    END
    RETURN    ${response}

Send PUT Request
    [Documentation]    Sends a PUT request with a JSON body and returns the response.
    [Arguments]    ${url}    ${body}    ${headers}=${None}
    IF    $headers is not None
        ${response}=    HTTP    ${url}    method=PUT    body=${body}    headers=${headers}
    ELSE
        ${response}=    HTTP    ${url}    method=PUT    body=${body}
    END
    RETURN    ${response}

Send DELETE Request
    [Documentation]    Sends a DELETE request and returns the response.
    [Arguments]    ${url}    ${headers}=${None}
    IF    $headers is not None
        ${response}=    HTTP    ${url}    method=DELETE    headers=${headers}
    ELSE
        ${response}=    HTTP    ${url}    method=DELETE
    END
    RETURN    ${response}

Send PATCH Request
    [Documentation]    Sends a PATCH request with a JSON body and returns the response.
    [Arguments]    ${url}    ${body}    ${headers}=${None}
    IF    $headers is not None
        ${response}=    HTTP    ${url}    method=PATCH    body=${body}    headers=${headers}
    ELSE
        ${response}=    HTTP    ${url}    method=PATCH    body=${body}
    END
    RETURN    ${response}

Response Status Should Be
    [Documentation]    Asserts that the response status matches the expected value.
    [Arguments]    ${response}    ${expected_status}
    Should Be Equal As Integers    ${response.status}    ${expected_status}
    ...    msg=Expected status ${expected_status} but got ${response.status}

Response Should Be OK
    [Documentation]    Asserts that the response status is in the 200-299 range.
    [Arguments]    ${response}
    Should Be True    ${response.ok}
    ...    msg=Expected successful response but got status ${response.status}

Response Body Should Contain Key
    [Documentation]    Asserts that the JSON response body contains the specified key.
    [Arguments]    ${response}    ${key}
    Dictionary Should Contain Key    ${response.body}    ${key}
    ...    msg=Response body does not contain key '${key}'

Response Body Value Should Be
    [Documentation]    Asserts that a specific field in the JSON response body matches the expected value.
    [Arguments]    ${response}    ${key}    ${expected_value}
    Dictionary Should Contain Key    ${response.body}    ${key}
    Should Be Equal As Strings    ${response.body}[${key}]    ${expected_value}

Wait For API Response On Action
    [Documentation]    Sets up a promise to capture a network response matching the given
    ...    URL pattern, performs a UI action (click), then waits for the response.
    ...    This is the standard pattern for capturing API calls triggered by user interaction.
    [Arguments]    ${url_matcher}    ${click_selector}    ${timeout}=30s
    ${promise}=    Promise To    Wait For Response    matcher=${url_matcher}    timeout=${timeout}
    Click    ${click_selector}
    ${response}=    Wait For    ${promise}
    RETURN    ${response}

Wait For API Request On Action
    [Documentation]    Sets up a promise to capture a network request matching the given
    ...    URL pattern, performs a UI action (click), then waits for the request.
    [Arguments]    ${url_matcher}    ${click_selector}    ${timeout}=30s
    ${promise}=    Promise To    Wait For Request    matcher=${url_matcher}    timeout=${timeout}
    Click    ${click_selector}
    ${request}=    Wait For    ${promise}
    RETURN    ${request}
