# Auth (mock)

Every field here is `ASSUMPTION(api)`: no contract exists (STATUS D-001).
The mock lives in `assets/mock/auth.json`; `FakeAuthDataSource` reads it.

| Call | Sends | Answers |
|---|---|---|
| Sign in | email, password | 200 account · 401 `invalid_credentials` |
| Register | clinic_name, email, password | 200 account (status `pending`) · 409 `email_taken` |
| Reset link | email | 200 always (never reveals an account) |
| Sign out | — | 200 |
| Change password | current, new | 200 · 422 `password_invalid` with `field_codes {current: [wrong]}` (never 401, it would end the session) |

Account: `email`, `clinic_name`, `status` (`approved` \| `pending`). There is
no rejected status (CM-ACC-05).

## Mock accounts
Two clinics are in the mock file: one approved (lands on Today) and one
waiting for approval (shows PendingApproval). Any other details show the
"wrong details" message. Registrations are kept in memory until restart.
