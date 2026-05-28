# SMS Notifications - Quick Start

Get text messages when people use your QR code generator!

## 3-Step Setup

### 1. Update `.env` with your phone number and carrier

```bash
# Edit .env file
SMS_PHONE_NUMBER=5551234567      # Your 10-digit phone number
SMS_CARRIER_GATEWAY=vtext.com    # Your carrier (see table below)
```

### 2. Choose your carrier gateway

| Your Carrier | Use This Gateway |
|--------------|------------------|
| AT&T | `txt.att.net` |
| Verizon | `vtext.com` |
| T-Mobile | `tmomail.net` |
| Sprint | `messaging.sprintpcs.com` |
| Google Fi | `msg.fi.google.com` |

### 3. Restart server

```bash
bin/dev
```

## Example Text Message

```
QR Created 10/11 02:30PM
Anonymous: abc123
URL: https://example.com
```

## Testing

Generate a QR code from your site. You'll get a text in 5-30 seconds!

---

**Note:** In development, emails open in browser (letter_opener). For production SMS, configure SMTP settings.

See [full documentation](./sms-notifications.md) for troubleshooting and advanced setup.
