# Payment Error Resolution Guide

## Error Summary
```
Failed to load resource: identitytoolkit.googleapis.com/v1/accounts:signInWithPassword
Status: 400 Bad Request
```

This error occurs when Firebase authentication fails with an invalid request.

---

## Immediate Actions

### 1. Check Email Verification ⭐ (Most Common Issue)

**The #1 reason for the 400 error:**

1. **After registering**, check your **email inbox** for a verification link
2. **Look in**: Inbox AND Spam folder
3. **From**: firebase@firebase.google.com or noreply@firebase.com
4. **Click the link** to verify your email
5. **Then try logging in again**

**If you didn't receive the email:**
- Go back to Register screen
- Enter the same email address again
- You should get a new verification email

### 2. Check Your Credentials

Ensure you're entering the **exact same credentials** you registered with:
- ✅ Email address (must be correct case)
- ✅ Password (passwords are case-sensitive)
- ✅ Both fields filled in

### 3. Verify Internet Connection

- ✅ Switch to WiFi if on mobile data
- ✅ Turn off then on WiFi/mobile data
- ✅ Check if other apps can connect to internet

### 4. Clear App Data

**Android:**
```
Settings → Apps → RecipeBox → Storage → Clear Cache & Clear Data
```

**iOS:**
```
Settings → General → iPhone Storage → RecipeBox → Offload App
Then reinstall the app
```

---

## Diagnostic Tools

### Built-in Diagnostics Screen
We've added a diagnostics feature to help debug:

1. Log in (if possible)
2. Go to Settings/Profile
3. Look for "Diagnostics" option
4. Run the health check
5. Screenshot the results
6. Send to support if needed

### Manual Checks

**Check Firebase Console:**
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select project: `recipebox5`
3. Go to Authentication
4. Look for your account email
5. Check if email is verified (should have ✅)

**Check M-Pesa Credentials:**
1. Ensure these are set in `.env`:
   ```
   MPESA_CONSUMER_KEY=your_key
   MPESA_CONSUMER_SECRET=your_secret
   MPESA_SHORT_CODE=174379
   MPESA_PASS_KEY=your_pass_key
   ```
2. Verify at [Safaricom Developer Portal](https://developer.safaricom.co.ke/)

---

## Payment Flow Troubleshooting

### Step 1: Authentication (Login)
If you can't log in with a 400 error:
- [ ] Check email is verified
- [ ] Check email spelling
- [ ] Check password is correct
- [ ] Try password reset if forgotten
- [ ] Clear app cache and retry

### Step 2: Navigate to Exotic Recipe
If you logged in successfully but payment fails:
- [ ] Make sure you're viewing an exotic recipe (look for lock icon)
- [ ] Click "Unlock for KES X" button

### Step 3: Payment Dialog
- [ ] Select payment method (M-Pesa or Card)
- [ ] For M-Pesa: Enter phone number in format: 0712345678
- [ ] Click "Pay Now"

### Step 4: Complete Payment
- [ ] Look for STK prompt on your phone (M-Pesa)
- [ ] Enter M-Pesa PIN
- [ ] Wait for confirmation

### Step 5: Unlock Confirmation
- [ ] Check app for success message
- [ ] Recipe should show full content
- [ ] If not, log out and back in to refresh

---

## Common Errors & Solutions

### "Please verify your email"
**Solution:**
- Check inbox and spam for verification email
- Click verification link
- Try logging in again

### "No account found with this email"
**Solution:**
- Go to Register screen
- Create account with the same email
- Verify email
- Log in

### "Incorrect password"
**Solution:**
- Double-check password (case-sensitive)
- Try password reset: look for "Forgot Password" link

### "Too many login attempts"
**Solution:**
- Wait 15-30 minutes
- OR use "Forgot Password" to reset and login with new password

### "M-Pesa payment failed: STK Push Failed"
**Solutions:**
1. Check M-Pesa credentials in `.env`
2. Ensure phone has airtime/credit
3. Verify phone number format (0712345678)
4. Check internet connection
5. Try again in a few moments

### "Network connection failed"
**Solution:**
- Check WiFi/mobile data connection
- Try WiFi instead of mobile data
- Restart app
- Check device internet connectivity

---

## Step-by-Step Recovery

### For Login Issues:

```
1. Open app
2. Check if you see "Create Account" (means not logged in)
3. If yes:
   a. Click Register
   b. Check inbox for verification email
   c. Click email verification link
   d. Go back to login
   e. Enter email and password
   f. Click Login

4. If email not verified message:
   a. Check spam folder for verification email
   b. If not there, register again
   c. Check inbox for new verification email
   d. Click link and verify
   e. Try login again

5. If still getting 400 error:
   a. Clear app cache
   b. Uninstall and reinstall app
   c. Try again
```

### For Payment Issues (if logged in):

```
1. Navigate to exotic recipe (has lock icon)
2. Click "Unlock for KES X"
3. Choose payment method:
   - M-Pesa: Enter phone 0712345678
   - Card: Use card form
4. Click "Pay Now"
5. Complete payment:
   - M-Pesa: Confirm PIN on phone
   - Card: Follow Stripe form
6. Wait for success message
7. If successful, recipe unlocks immediately
8. If not, log out and back in to refresh
```

---

## Prevention

### Do's ✅
- ✅ Verify email immediately after registering
- ✅ Keep strong password
- ✅ Keep internet connection stable during payment
- ✅ Save payment receipts
- ✅ Log out on shared devices

### Don'ts ❌
- ❌ Don't share your password
- ❌ Don't use weak passwords
- ❌ Don't attempt payment on weak network
- ❌ Don't refresh app during payment
- ❌ Don't close browser/app mid-transaction

---

## When to Contact Support

Contact support if:
- [ ] Email verification link doesn't work
- [ ] Account locked for too many attempts
- [ ] Payment processed but recipe not unlocked
- [ ] Payment failed but money deducted
- [ ] Persistent 400 errors after trying all steps above
- [ ] Need to reset account

**Support Contact:**
- Email: support@recipebox.app
- WhatsApp: +254 7XX XXX XXXX
- Provide:
  - Email used
  - Error message (screenshot)
  - Timestamp of issue
  - Device/OS info

---

## Technical Details

### What is Error 400?
- Status code for "Bad Request"
- Firebase received invalid data
- Usually: wrong credentials, expired token, or network issue

### What is identitytoolkit.googleapis.com?
- Firebase's authentication API
- Handles sign-in, sign-up, password reset
- Requests come from your app to Firebase servers

### Why does it happen during payment?
Payment doesn't directly call identitytoolkit, so this error during payment usually means:
1. Your authentication token expired
2. You got logged out for some reason
3. Network interrupted the session
4. Firebase session is invalid

**Solution:** Log out completely and log back in.

---

## Quick Reference Card

| Issue | Quick Fix |
|-------|-----------|
| Can't log in, 400 error | Verify email from inbox |
| Email not verified | Check spam folder for verification email |
| Wrong password | Click "Forgot Password" to reset |
| Too many attempts | Wait 15-30 minutes or reset password |
| No account | Go to Register and create account |
| Payment fails | Verify logged in, check internet, try again |
| Account disabled | Contact support |
| Still getting errors | Clear cache, reinstall app, try again |

---

## Resources

- **Firebase Docs**: https://firebase.google.com/docs/auth/troubleshoot-auth
- **Safaricom Daraja**: https://developer.safaricom.co.ke/
- **App Status**: Check if issue is widespread
- **Troubleshooting Guide**: See TROUBLESHOOTING.md

