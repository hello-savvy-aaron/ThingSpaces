# Authentication System

## Overview

ThingSpaces uses a hybrid authentication system supporting:
- **Email/Password**: Traditional authentication
- **OAuth**: Google, GitHub
- **SMS**: Phone number with verification code

All authentication is session-based with database-backed sessions.

## Core Components

### Authentication Concern

**Location**: `app/controllers/concerns/authentication.rb`

Included in `ApplicationController` to provide authentication to all controllers.

**Key methods**:
- `authenticated?` - Check if user is signed in
- `require_authentication` - Before action to enforce authentication
- `allow_unauthenticated_access` - Opt-out of authentication requirement
- `start_new_session_for(user)` - Create session and set cookie
- `terminate_session(session)` - Destroy session and clear cookie
- `resume_session` - Restore session from cookie

### Current Attributes

**Location**: `app/models/current.rb`

Provides request-scoped access to session and user:

```ruby
Current.session  # => Session instance for this request
Current.user     # => User instance for this request
```

### Models

**User** (`app/models/user.rb`):
- Email/password authentication via `has_secure_password`
- OAuth identity associations via `has_many :omni_auth_identities`
- Factory method for OAuth user creation: `User.from_omniauth(auth_hash)`

**Session** (`app/models/session.rb`):
- Belongs to user
- Tracks `user_agent` and `ip_address`
- Allows multiple concurrent sessions per user

**OmniAuthIdentity** (`app/models/omni_auth_identity.rb`):
- Links users to OAuth providers
- Stores `provider` (google_oauth2, github) and `uid` (provider's user ID)
- Allows multiple OAuth providers per user

## Email/Password Authentication

### Sign Up Flow

**Route**: `POST /session/sign_up`
**Controller**: `Sessions::SignUpsController#create`

```ruby
def create
  user = User.new(user_params)

  if user.save
    start_new_session_for(user)
    redirect_to root_path, notice: "Signed up successfully"
  else
    render :new, status: :unprocessable_entity
  end
end

private

def user_params
  params.require(:user).permit(:email_address, :password, :password_confirmation)
end
```

### Sign In Flow

**Route**: `POST /session`
**Controller**: `SessionsController#create`

```ruby
def create
  if user = User.authenticate_by(email_address: params[:email_address], password: params[:password])
    start_new_session_for(user)
    redirect_to root_path, notice: "Signed in successfully"
  else
    flash.now[:alert] = "Invalid email or password"
    render :new, status: :unprocessable_entity
  end
end
```

**Rate limiting**: 10 attempts per 3 minutes from same IP address.

### Sign Out Flow

**Route**: `DELETE /session`
**Controller**: `SessionsController#destroy`

```ruby
def destroy
  terminate_session(Current.session)
  redirect_to root_path, notice: "Signed out successfully"
end
```

## OAuth Authentication

### Configuration

**Location**: `config/initializers/omniauth_providers.rb`

Credentials loaded from:
1. Environment variables (recommended)
2. Rails credentials (`bin/rails credentials:edit`)

**Environment variables**:
```bash
GOOGLE_CLIENT_ID=your_client_id
GOOGLE_CLIENT_SECRET=your_client_secret
GITHUB_CLIENT_ID=your_client_id
GITHUB_CLIENT_SECRET=your_client_secret
```

**Rails credentials**:
```yaml
oauth:
  google:
    client_id: xxx
    client_secret: yyy
  github:
    client_id: xxx
    client_secret: yyy
```

### OAuth Providers

- **google_oauth2**: Google Sign-In
- **github**: GitHub OAuth
- **developer**: Development/testing only (auto-approves)

### OAuth Flow

1. **User clicks "Sign in with Google"**
   ```erb
   <%= link_to "Sign in with Google",
       "/auth/google_oauth2",
       method: :post,
       data: { turbo: false },
       class: "btn btn-outline" %>
   ```

2. **User redirected to provider** (Google/GitHub)

3. **Provider redirects to callback**
   **Route**: `GET /auth/:provider/callback`
   **Controller**: `Sessions::OmniAuthsController#create`

4. **App processes OAuth data**:

```ruby
def create
  auth_hash = request.env["omniauth.auth"]

  # Find or create OAuth identity
  identity = OmniAuthIdentity.find_by(provider: auth_hash.provider, uid: auth_hash.uid)

  if identity
    # Existing identity - sign in
    start_new_session_for(identity.user)
    redirect_to root_path, notice: "Signed in with #{auth_hash.provider.titleize}"
  else
    # New identity
    if authenticated?
      # User already signed in - link account
      Current.user.omni_auth_identities.create!(
        provider: auth_hash.provider,
        uid: auth_hash.uid
      )
      redirect_to edit_user_path(Current.user), notice: "Account linked successfully"
    else
      # Create new user from OAuth data
      user = User.from_omniauth(auth_hash)
      if user.persisted?
        start_new_session_for(user)
        redirect_to root_path, notice: "Signed up with #{auth_hash.provider.titleize}"
      else
        redirect_to sign_up_path, alert: "Could not create account"
      end
    end
  end
end
```

### OAuth User Factory

**Location**: `app/models/user.rb`

```ruby
def self.from_omniauth(auth_hash)
  user = User.find_or_initialize_by(email_address: auth_hash.info.email)

  user.assign_attributes(
    name: auth_hash.info.name,
    password: SecureRandom.hex(32) # Random password for OAuth users
  )

  user.save

  if user.persisted?
    user.omni_auth_identities.create!(
      provider: auth_hash.provider,
      uid: auth_hash.uid
    )
  end

  user
end
```

### OAuth Failure Handling

**Route**: `GET /auth/failure`
**Controller**: `Sessions::OmniAuthsController#failure`

```ruby
def failure
  redirect_to sign_in_path, alert: "Authentication failed: #{params[:message]}"
end
```

## SMS Authentication

6-digit code sent to phone, expires in 10 minutes.

**Routes**: `PhoneSessionsController` - new, create, verify, confirm

**Models**:
- User: `phone_number`, `phone_verified_at`
- PhoneVerification: temp codes, 10min expiry, IP tracking

**Flow**: Enter phone → receive code → verify → auto sign-in

**Dev mode**: Code shown in flash (no SMS sent)

**Production**: Add `twilio-ruby`, configure ENV vars, create `SmsService`

## Session Management

### Creating Sessions

```ruby
# In any controller
start_new_session_for(user)
```

**What happens**:
1. Creates `Session` record with `user_agent` and `ip_address`
2. Sets signed, permanent, httponly cookie with session ID
3. Sets `Current.session` for request

### Accessing Current User

```ruby
# In controllers or views
Current.user         # => User instance or nil
Current.session      # => Session instance or nil
authenticated?       # => true/false

# Require authentication
class PostsController < ApplicationController
  before_action :require_authentication
end

# Allow public access
class HomesController < ApplicationController
  allow_unauthenticated_access only: [:index]
end
```

### Multiple Sessions

Users can have multiple concurrent sessions (e.g., desktop + mobile). Each session tracked independently.

**View all sessions**:
```ruby
Current.user.sessions.active  # All active sessions
```

**Revoke specific session**:
```ruby
session = Current.user.sessions.find(params[:id])
terminate_session(session)
```

**Revoke all other sessions**:
```ruby
Current.user.sessions.where.not(id: Current.session.id).destroy_all
```

## Security Features

### Password Security

- **has_secure_password**: Uses bcrypt for hashing (cost factor 12)
- **Timing-safe comparison**: `User.authenticate_by` prevents timing attacks
- **Password requirements**: Minimum 8 characters (configurable)
- **Password parameter filtering**: Never logged

### Session Security

- **Signed cookies**: Tamper-proof session IDs
- **Httponly flag**: JavaScript cannot access session cookie
- **Permanent cookies**: Sessions persist across browser restarts
- **IP + User Agent tracking**: Detect session hijacking
- **Database-backed**: Can revoke sessions server-side

### OAuth Security

- **CSRF protection**: `omniauth-rails_csrf_protection` gem
- **State parameter**: Validates OAuth callbacks
- **HTTPS only**: OAuth redirects require HTTPS in production
- **Nonce validation**: Prevents replay attacks

### Rate Limiting

**Login attempts**: Limited to 10 per 3 minutes from same IP.

```ruby
throttle("logins/ip", limit: 10, period: 3.minutes) do |req|
  req.ip if req.path == "/session" && req.post?
end
```

**Sign up attempts**: Limited to 5 per hour from same IP.

```ruby
throttle("signups/ip", limit: 5, period: 1.hour) do |req|
  req.ip if req.path == "/session/sign_up" && req.post?
end
```

## Common Patterns

### Protecting Actions

```ruby
class PostsController < ApplicationController
  # Require authentication for all actions
  before_action :require_authentication

  # Or allow public access to specific actions
  allow_unauthenticated_access only: [:index, :show]

  def index
    # Only show user's posts if authenticated
    @posts = authenticated? ? Current.user.posts : Post.published
  end
end
```

### Account Linking

Allow users to link multiple OAuth providers to one account:

```erb
<!-- In user settings -->
<% if Current.user.omni_auth_identities.exists?(provider: "google_oauth2") %>
  <p>✓ Google account linked</p>
<% else %>
  <%= link_to "Link Google Account",
      "/auth/google_oauth2",
      method: :post,
      data: { turbo: false },
      class: "btn btn-sm btn-outline" %>
<% end %>
```

**Controller** handles linking if user already authenticated (see OAuth Flow above).

### Email Verification

Not yet implemented. To add:

1. Add `email_verified_at` column to users table
2. Generate verification token on sign up
3. Send verification email with link
4. Mark verified when user clicks link
5. Require verification before certain actions

### Password Reset

Not yet implemented. To add:

1. Add `password_reset_token` and `password_reset_sent_at` to users
2. Generate token and send reset email
3. Validate token hasn't expired (< 2 hours)
4. Allow password update with valid token
5. Clear token after use

### Two-Factor Authentication

Not yet implemented. To add:

1. Add `otp_secret` to users table
2. Generate QR code with TOTP secret
3. Require OTP verification after password authentication
4. Provide backup codes for recovery

## Testing Authentication

### System Tests

```ruby
# test/system/authentication_test.rb
class AuthenticationTest < ApplicationSystemTestCase
  test "signing up with email" do
    visit sign_up_path

    fill_in "Email", with: "test@example.com"
    fill_in "Password", with: "password123"
    fill_in "Password confirmation", with: "password123"

    click_button "Sign Up"

    assert_text "Signed up successfully"
    assert_selector "a", text: "Sign Out"
  end

  test "signing in with email" do
    user = users(:one)  # From fixtures

    visit sign_in_path

    fill_in "Email", with: user.email_address
    fill_in "Password", with: "password"  # Fixture password

    click_button "Sign In"

    assert_text "Signed in successfully"
  end
end
```

### Controller Tests

```ruby
# test/controllers/posts_controller_test.rb
class PostsControllerTest < ActionDispatch::IntegrationTest
  test "requires authentication" do
    get posts_path
    assert_redirected_to sign_in_path
  end

  test "authenticated users can view posts" do
    sign_in_as(users(:one))
    get posts_path
    assert_response :success
  end
end

# test/test_helper.rb
def sign_in_as(user)
  post session_url, params: {
    email_address: user.email_address,
    password: "password"
  }
end
```

## Troubleshooting

### "Invalid Authenticity Token"

**Cause**: CSRF token mismatch
**Fix**: Add `data: { turbo: false }` to OAuth sign-in links

### "OAuth credentials missing"

**Cause**: Environment variables or credentials not configured
**Fix**: Set environment variables or run `bin/rails credentials:edit`

### "Session not persisting"

**Cause**: Cookie not being set
**Fix**: Check `session_id` cookie is present with httponly flag

### "User signed out unexpectedly"

**Cause**: Session record deleted or cookie expired
**Fix**: Check session exists in database, verify cookie settings

## See Also

- [Architecture Overview](architecture.md) - Session architecture details
- [Conventions and Patterns](conventions.md) - Authentication conventions
- [Testing Guide](testing.md) - Testing authentication flows
