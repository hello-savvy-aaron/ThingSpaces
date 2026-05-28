# SMS Notifications Setup

Get free text message notifications whenever someone uses your QR code generator!

## How It Works

This system uses **email-to-SMS gateways** - a free service provided by all major phone carriers. When someone generates a QR code, the app sends an email to a special address that your carrier converts to a text message.

**No third-party services, no signup, completely free!**

## Setup Instructions

### Step 1: Find Your Carrier Gateway

Each carrier has a special email domain for SMS:

| Carrier | Gateway Domain |
|---------|---------------|
| AT&T | `txt.att.net` |
| Verizon | `vtext.com` |
| T-Mobile | `tmomail.net` |
| Sprint | `messaging.sprintpcs.com` |
| Google Fi | `msg.fi.google.com` |
| Metro PCS | `mymetropcs.com` |
| Boost Mobile | `sms.myboostmobile.com` |
| Cricket | `sms.cricketwireless.net` |
| U.S. Cellular | `email.uscc.net` |

### Step 2: Configure Your Environment

Edit your `.env` file and add:

```bash
# Your 10-digit phone number (no dashes, spaces, or country code)
SMS_PHONE_NUMBER=5551234567

# Your carrier's gateway domain (from table above)
SMS_CARRIER_GATEWAY=vtext.com
```

**Example for AT&T:**
```bash
SMS_PHONE_NUMBER=5551234567
SMS_CARRIER_GATEWAY=txt.att.net
```

### Step 3: Restart Your Server

After updating `.env`, restart your Rails server:

```bash
# Stop the server (Ctrl+C)
# Then restart it
bin/dev
```

## What You'll Receive

When someone creates a QR code, you'll get a text message like:

```
QR Created 10/11 02:30PM
Anonymous: abc123
URL: https://example.com
```

**Message includes:**
- Timestamp of creation
- User type (Anonymous or User)
- Short code generated
- Original URL (truncated to 60 chars if long)

## Testing

To test that it works, generate a QR code from your site. You should receive a text within a few seconds.

If you don't receive a message:

1. **Check your phone number** - Should be 10 digits, no formatting
2. **Verify carrier gateway** - Make sure it matches your carrier exactly
3. **Check Rails logs** - Look for errors in `log/development.log`
4. **Test your carrier gateway** - Send a test email to `YOURPHONE@gateway.com` from Gmail

## Technical Details

### Delivery Time
- Email-to-SMS typically delivers within **5-30 seconds**
- Uses `deliver_later` so it won't slow down QR generation

### Message Limits
- Most carriers allow **unlimited free SMS** via email gateway
- Messages are limited to 160 characters for best compatibility
- Long messages may be split into multiple texts

### Privacy & Security
- Only you receive notifications (configured to your phone)
- No third parties involved
- SMS gateway email is never exposed to users
- IP addresses and user agents are logged but not texted

## Troubleshooting

### Not receiving texts?

**Check environment variables:**
```bash
bin/rails runner "puts ENV['SMS_PHONE_NUMBER']"
bin/rails runner "puts ENV['SMS_CARRIER_GATEWAY']"
```

**Test the mailer directly:**
```bash
bin/rails runner "qr = QrCode.last; SmsNotificationMailer.qr_code_created(qr).deliver_now"
```

**Check Rails logs:**
```bash
tail -f log/development.log
```

### Getting duplicate messages?

This happens if you have multiple server processes running. Make sure only one `bin/dev` or `bin/rails server` is active.

### Message format looks wrong?

Some carriers add their own formatting. The base message is plain text without HTML.

## Disabling Notifications

To temporarily disable SMS notifications without removing your config:

```bash
# Comment out the variables in .env
# SMS_PHONE_NUMBER=5551234567
# SMS_CARRIER_GATEWAY=vtext.com
```

Or remove them entirely. The app will silently skip SMS sending if these aren't configured.

## Cost

**100% FREE!**

- Email-to-SMS gateways are free services from carriers
- No per-message charges
- No signup or registration required
- Works with any email provider (Gmail, etc.)

## Customizing Messages

To customize the SMS message format, edit:

```
app/views/sms_notification_mailer/qr_code_created.text.erb
```

Keep messages under 160 characters for best compatibility.
