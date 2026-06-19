# Troubleshooting Guide: Payment & Authentication Errors

## Error: "Failed to load resource: status 400" from identitytoolkit.googleapis.com

### What This Means
This error occurs when Firebase authentication fails during login. The 400 status code means "Bad Request" - usually indicating incorrect credentials or misconfiguration.

### Solutions

#### 1. Check Your Login Credentials
- **Email Format**: Ensure you're entering a valid email address (e.g., `user@example.com`)
- **Password**: Make sure your password is correct (passwords are case-sensitive)
- **Account Exists**: Verify you've registered this account. If not, click "Create Account"

#### 2. Verify Your Email Address
**Most Common Cause**: Your email hasn't been verified.

- Check your **inbox** and **spam folder** for a verification email from Firebase
- The email should be from: `noreply@firebase.com` or `firebase@firebase.google.com`
- Click the verification link in that email
- Try logging in again after verification

**Didn't receive the email?**
1. Go to the Register screen
2. Enter the same email address
3. You should receive a new verification email

#### 3. Check Internet Connection
- Ensure you have a **stable internet connection**
- Try connecting to WiFi if using mobile data
- If on mobile data, try again with WiFi

#### 4. Clear App Cache (Mobile)
**Android:**
1. Settings → Apps → RecipeBox → Storage → Clear Cache
2. Restart the app

**iOS:**
1. Settings → General → iPhone Storage → RecipeBox
2. Offload App, then reinstall

#### 5. Check Firebase Project Configuration
The app uses Firebase project: `recipebox5`

Verify it's properly configured:
- Project should be active in [Firebase Console](https://console.firebase.google.com)
- Authentication should be enabled
- Firestore Database should be created

---

## Error: "Failed to load resource: status 400" from Google Logo

### What This Means
This is a network/CORS issue loading the Google logo from Wikimedia. It's not critical for functionality.

### Solution
This usually resolves itself. If it persists:
1. Check internet connection
2. Restart the app
3. Try again

It won't prevent you from logging in or paying.

---

## Error During Payment ("M-Pesa payment failed")

### Before Payment
1. ✅ Ensure you're **logged in and email is verified**
2. ✅ Verify you have an **internet connection**
3. ✅ Ensure you have **credit/airtime on your phone** for M-Pesa

### M-Pesa Specific Issues

#### "Please enter your phone number"
- Enter your Kenyan phone number in one of these formats:
  - `0712345678` (local format)
  - `254712345678` (international format)
  - `+254712345678` (with plus sign)

#### "STK Push Failed" or "M-Pesa error"
Possible causes:
1. **Invalid Credentials in .env**
   - Check your MPESA_CONSUMER_KEY
   - Check your MPESA_CONSUMER_SECRET
   - Contact your M-Pesa developer account for correct credentials

2. **No Airtime**
   - Ensure you have sufficient airtime/credit
   - M-Pesa prompts require active account

3. **Wrong Phone Number**
   - Double-check the phone number
   - Must be registered with M-Pesa

4. **Network Issue**
   - Try again in a few moments
   - Check your phone signal

5. **Account Disabled**
   - Contact Safaricom customer care if your account is locked

### Testing M-Pesa (Sandbox)
For development/testing:
- **Test Phone**: `254708374149`
- **Test Amount**: Any amount (won't be charged)
- **Environment**: Uses Safaricom sandbox servers

---

## Error: "User not found" or "No account with this email"

### Solution
1. Check the email spelling
2. Register a new account at the Register screen
3. Verify the email after registration
4. Try logging in again

---

## Error: "Too many login attempts"

### What This Means
You've tried logging in too many times with wrong credentials. Firebase temporarily blocks login.

### Solution
**Wait 15-30 minutes**, then try again.

**To recover faster:**
1. Click "Forgot Password"
2. Enter your email
3. Check your email for password reset link
4. Reset your password
5. Log in with new password

---

## Error: "Account has been disabled"

### What This Means
A developer or admin disabled your account.

### Solution
Contact the app support team for assistance.

---

## Step-by-Step Payment Debug Checklist

### Before Payment
- [ ] Logged in successfully
- [ ] Email address is verified
- [ ] Internet connection is stable
- [ ] You can see the exotic recipe page
- [ ] "Unlock for KES X" button is visible

### During Payment
- [ ] Select payment method (M-Pesa or Card)
- [ ] For M-Pesa: Enter phone in correct format
- [ ] Click "Pay Now"
- [ ] Look for the STK prompt on your phone
- [ ] Enter M-Pesa PIN when prompted

### After Payment
- [ ] Check your phone for M-Pesa confirmation message
- [ ] Return to app and wait for completion message
- [ ] Recipe should now be unlocked
- [ ] Close recipe and reopen - content should still be visible

---

## Still Having Issues?

### Collect Debug Information
When contacting support, provide:
1. **Email address** used for login
2. **Phone number** used for M-Pesa
3. **Exact error message** shown
4. **Timestamp** of when the error occurred
5. **Network type** (WiFi/Mobile data)
6. **Device** (iPhone/Android) and OS version

### Contact Information
- **Email**: support@recipebox.app
- **WhatsApp**: +254 7XX XXX XXXX
- **Firebase Status**: https://status.firebase.google.com

---

## Prevention Tips

### General Best Practices
✅ Always verify your email after registering
✅ Use strong, memorable passwords
✅ Keep your account email updated
✅ Log out on shared devices
✅ Don't share your password

### Payment Best Practices
✅ Ensure M-Pesa account is active
✅ Keep sufficient airtime/credit
✅ Use stable internet connection
✅ Have correct phone number on file
✅ Save payment receipts for your records

---

## Common Q&A

**Q: Why do I need to verify my email?**
A: Email verification confirms you own the email address and enables password recovery.

**Q: Is my payment information secure?**
A: Yes. We use encrypted connections and don't store full card details. M-Pesa payments go through official Safaricom channels.

**Q: Can I change my payment method after starting?**
A: Yes, the payment dialog lets you switch between M-Pesa and Card before confirming.

**Q: What if my payment succeeded but recipe didn't unlock?**
A: The purchase is recorded. Try logging out and back in. If still not working, contact support with your payment reference.

**Q: Can I get a refund?**
A: Refunds available within 30 days of purchase. Contact support with your payment reference.

**Q: How long does payment take?**
A: M-Pesa STK push is instant. Recipe unlocks immediately upon confirmation.

---

## Advanced Troubleshooting

### Check Firebase Console
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select project: `recipebox5`
3. Check:
   - Authentication → Users (verify your account exists)
   - Firestore → Collections → purchases (verify purchases are recorded)
   - Firestore → Collections → users (verify user data)

### Check M-Pesa Credentials
If M-Pesa isn't working:
1. Go to [Safaricom Developer Portal](https://developer.safaricom.co.ke/)
2. Log in to your account
3. Verify:
   - App is registered
   - Consumer Key and Secret are correct
   - Your Paybill/Till number matches MPESA_SHORT_CODE in .env
   - Account has not exceeded rate limits

### Enable Browser Console Logging
For web version:
1. Press `F12` or `Cmd+Option+I`
2. Go to Console tab
3. Look for red error messages
4. Screenshot and share with support

