# Exotic Recipe Payment System Setup Guide

## Overview
Users must pay to unlock exotic recipes. The app supports both M-Pesa and card payments.

## Features
- ✅ Exotic recipes marked with lock icon
- ✅ Access control (admin/purchasers only)
- ✅ M-Pesa payment via Daraja API
- ✅ Card payment via Stripe
- ✅ Purchase history tracking in Firestore
- ✅ Premium pricing for exotic recipes

## Configuration

### 1. M-Pesa Setup (Daraja API)

Update `.env` with your M-Pesa credentials:
```
MPESA_CONSUMER_KEY=your_consumer_key
MPESA_CONSUMER_SECRET=your_consumer_secret
MPESA_SHORT_CODE=174379  # Your paybill number
MPESA_PASS_KEY=your_pass_key
```

**Where to get these:**
1. Register at [Safaricom Developer Portal](https://developer.safaricom.co.ke/)
2. Create an app and get Consumer Key & Secret
3. Generate a Pass Key for STK Push
4. Use your paybill number as SHORT_CODE

**Testing in Sandbox:**
- Test phone: `254708374149`
- Credentials provided by Safaricom for testing

### 2. Stripe Setup (Optional)

Update `.env`:
```
STRIPE_PUBLISHABLE_KEY=pk_test_your_key
```

Note: Stripe requires a backend to create PaymentIntents securely.

### 3. Firebase Firestore Rules

Add these rules to allow purchase tracking:
```
match /users/{userId}/purchases/{recipeId} {
  allow create: if request.auth.uid == userId;
  allow read: if request.auth.uid == userId;
  allow list: if request.auth.uid == userId;
}
```

## How It Works

### User Flow
1. User browses recipes
2. Exotic recipes show lock icon with price
3. User clicks "Unlock for KES X"
4. Payment dialog appears with two options:
   - **M-Pesa**: Enter phone → STK prompt → Complete on phone
   - **Card**: Card payment form (Stripe)
5. Payment processed → Recipe unlocked → User sees instructions & nutrition

### Admin Access
- Admins have free access to all recipes
- No payment required for exotic recipes

### Purchase Storage
- Purchases stored in: `users/{userId}/purchases/{recipeId}`
- Includes: amount, reference, timestamp, status
- Recipe access count incremented on purchase

## Code Structure

### Files Modified/Created
1. **payment_service.dart** - M-Pesa & Stripe integration
2. **payment_dialog.dart** - UI for payment selection
3. **recipe_detail_screen.dart** - Payment integration
4. **purchase_provider.dart** - Purchase management
5. **.env** - Configuration

### Key Methods

#### PaymentService.chargeMpesa()
```dart
final result = await PaymentService.chargeMpesa(
  phoneNumber: '0712345678',
  amountKES: 45.0,
  recipeId: 'recipe_id',
  recipeName: 'Lobster Bisque',
  consumerKey: consumerKey,
  consumerSecret: consumerSecret,
  shortCode: shortCode,
  passKey: passKey,
);
```

#### PurchaseProvider.recordPurchase()
```dart
await purchaseProvider.recordPurchase(
  userId: uid,
  recipeId: 'recipe_id',
  amount: 45.0,
  reference: 'mpesa_ref_123',
);
```

## Testing Checklist

- [ ] Free recipes load without unlock button
- [ ] Exotic recipes show lock icon and price
- [ ] Payment dialog shows M-Pesa and Card options
- [ ] M-Pesa phone validation works
- [ ] M-Pesa payment initiates STK push
- [ ] Card payment dialog opens
- [ ] Purchase recorded in Firestore
- [ ] Unlocked recipe shows full content
- [ ] Admin sees all recipes unlocked
- [ ] Re-opening unlocked recipe still shows content
- [ ] Purchase history appears in user dashboard

## Troubleshooting

### M-Pesa Payment Fails
1. Check credentials in `.env`
2. Ensure phone is in correct format: `0712345678` or `254712345678`
3. Verify API endpoints are correct (sandbox vs production)
4. Check Firebase rules allow purchases collection

### Payment Dialog Doesn't Show
1. Ensure flutter_dotenv is properly initialized
2. Check `.env` file is in root directory
3. Verify PaymentDialog import in recipe_detail_screen

### Purchase Not Recorded
1. Check user is authenticated
2. Verify Firebase Firestore rules
3. Check user document exists in `/users/{userId}`
4. Verify payment reference is returned from service

## Future Enhancements

- [ ] Webhook handling for M-Pesa callbacks
- [ ] Email receipts for purchases
- [ ] Subscription plans (weekly/monthly access)
- [ ] Recipe bundles/packages
- [ ] Purchase history screen
- [ ] Refund management
- [ ] Analytics dashboard
- [ ] Payment retry logic

## API Endpoints Used

- **M-Pesa OAuth**: `https://sandbox.safaricom.co.ke/oauth/v1/generate`
- **M-Pesa STK Push**: `https://sandbox.safaricom.co.ke/mpesa/stkpush/v1/processrequest`
- **Stripe**: Requires backend server

## Support
For issues or questions about the payment integration, refer to:
- [Safaricom Daraja Docs](https://developer.safaricom.co.ke/apis)
- [Stripe Documentation](https://stripe.com/docs)
- [Flutter Stripe Package](https://pub.dev/packages/flutter_stripe)
