# NeuroGrade AI - Email Troubleshooting Guide

## 🔍 Debugging Steps

### Step 1: Check Console Logs

When you click "Send Report" and enter an email, check your Flutter console/terminal for detailed debug output:

```
═══════════════════════════════════════════════
📧 EMAIL SENDING INITIATED
═══════════════════════════════════════════════
API URL: https://api.brevo.com/v3/smtp/email
API Key (first 20 chars): xkeysib-f4ee172006e...
Recipient Email: your@email.com
Student Name: [Student Name]
Subject: NeuroGrade AI - Performance Analysis Report
HTML Content Length: [size] chars

📤 Sending payload...
📨 API Response:
Status Code: 201
Response Body: {"messageId": "xxxxx"}
✅ Email sent successfully!
```

### Step 2: Understand Status Codes

| Status Code | Meaning                  | Solution                        |
| ----------- | ------------------------ | ------------------------------- |
| **201**     | ✅ Success               | Email queued for sending        |
| **200**     | ✅ Success               | Email accepted                  |
| **400**     | ❌ Bad Request           | Invalid email format or payload |
| **401**     | ❌ Authentication Failed | API key is invalid or expired   |
| **403**     | ❌ Forbidden             | API key lacks permissions       |
| **429**     | ❌ Rate Limited          | Too many requests sent          |
| Other       | ❌ Error                 | Check error message details     |

---

## 🚨 Common Issues & Fixes

### Issue 1: Status Code 401 - Authentication Failed

**Problem:** Email shows as sent but you don't receive it.

**Cause:** Invalid or expired Brevo API key.

**Solution:**

1. Go to [Brevo.com](https://brevo.com)
2. Log in to your account
3. Navigate to: **Settings → SMTP & API**
4. Copy your **API Key v3** (not v2)
5. Replace the key in `lib/services/email_service.dart`:
   ```dart
   static const String apiKey = 'YOUR_NEW_API_KEY_HERE';
   ```
6. Rebuild and test again

---

### Issue 2: Status Code 400 - Bad Request

**Problem:** API returns 400 error.

**Causes:**

- Invalid email address format
- Empty or malformed HTML content
- Sender email not verified in Brevo

**Solution:**

1. **Verify sender email in Brevo:**
   - Log in to Brevo
   - Go to: **Senders** or **Sender List**
   - Ensure `noreply@neurograde.com` is verified
   - If not verified, add it and verify via email link
2. **Test email format:**
   - Make sure recipient email is valid (e.g., user@gmail.com)
   - Check no special characters in email

3. **Check HTML content:**
   - The email template may have issues
   - Logs will show partial error details

---

### Issue 3: Email Delivered but Not Received

**Problem:** Status code 201 but no email arrives.

**Causes:**

- Email went to spam/junk folder
- Email blocked by ISP
- Sender reputation issue
- Brevo account not fully set up

**Solutions:**

**A. Check Spam/Junk:**

- Gmail: Check "All Mail" and "Spam" tabs
- Outlook: Check "Junk" folder
- Add `noreply@neurograde.com` to contacts to whitelist

**B. Verify Brevo Account:**

1. Log in to Brevo Dashboard
2. Go to: **Analytics → Transactional Emails** or **Mailings**
3. Check if email appears there
4. Check sending statistics and bounce/spam reports

**C. Verify Sender Domain:**

1. Add SPF, DKIM, DMARC records if required
2. Go to Brevo: **Settings → Senders → Domain Verification**
3. Complete any verification steps

**D. Check Recipient Address:**

- Verify the email address is correct
- Try sending to a different email address (Gmail, Outlook, etc.)

---

### Issue 4: Connection Timeout

**Problem:** Error message: "Request Timeout"

**Cause:** Internet connection issue or Brevo API is slow.

**Solution:**

1. Check your internet connection
2. Verify Brevo is not under maintenance
3. Try again after a few seconds
4. Check if your ISP blocks outbound API calls

---

### Issue 5: No Error but Still No Email

**Problem:** Everything looks successful but email never arrives.

**Debugging Steps:**

1. **Enable Maximum Logging:**
   - Check Flutter console output completely
   - Look for any error messages

2. **Test with Different Email:**
   - Try sending to a Gmail or Outlook address
   - Avoid corporate email addresses initially

3. **Verify Brevo Settings:**
   - Check monthly email limit hasn't been exceeded
   - Ensure account is in good standing (no suspensions)
   - Verify API key has correct permissions (SMTP Send)

4. **Check Email Logs in Brevo:**
   - Dashboard → Transactional Emails → Logs
   - See if email appears as "Sent" or "Failed"
   - Check for bounce/complaint status

---

## 🔧 Advanced Debugging

### Enable Full Request Logging

To see exact API requests being sent, check the console output. The service now logs:

- Request headers
- Request body (first 100 chars)
- Full response status
- Full response body
- Response headers
- Detailed error messages

### Manual Testing

You can test the Brevo API manually using cURL:

```bash
curl --request POST \
  --url https://api.brevo.com/v3/smtp/email \
  --header 'accept: application/json' \
  --header 'api-key: YOUR_API_KEY' \
  --header 'content-type: application/json' \
  --data '{
    "sender": {
      "name": "NeuroGrade AI",
      "email": "noreply@neurograde.com"
    },
    "to": [
      {
        "email": "recipient@example.com",
        "name": "Test Student"
      }
    ],
    "subject": "Test Email",
    "htmlContent": "<h1>Test</h1>"
  }'
```

---

## ✅ Verification Checklist

Before assuming there's a problem, verify:

- [ ] Console shows Status Code 201 or 200
- [ ] Recipient email address is correctly entered
- [ ] Checked spam/junk folder
- [ ] Brevo API key is current (not expired)
- [ ] Sender email is verified in Brevo
- [ ] Internet connection is stable
- [ ] Brevo account is in good standing
- [ ] Tested with different email address
- [ ] Checked Brevo Analytics dashboard

---

## 📞 Support Resources

- **Brevo API Docs:** https://developers.brevo.com/docs/send-transactional-email
- **Brevo Support:** https://www.brevo.com/support/
- **Common Issues:** https://help.brevo.com/

---

## 🎯 Quick Fix Checklist

1. **Not receiving emails?**
   - Check Brevo dashboard → Sender verified?
   - Check console → Status 201?
   - Check spam folder?
   - Try different email address?

2. **Getting 401 error?**
   - Update API key in email_service.dart
   - Verify key in Brevo → Settings → SMTP & API

3. **Getting 400 error?**
   - Verify sender email is verified in Brevo
   - Check email format is valid
   - Look at error message in console

4. **Timeout errors?**
   - Check internet connection
   - Try again after 30 seconds
   - Check ISP isn't blocking API calls

---

**Last Updated:** May 8, 2026

**Debug Mode:** The email service now includes comprehensive logging to help identify issues quickly.
