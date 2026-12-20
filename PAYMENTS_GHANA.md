# Ghana MoMo payment integration requirements

The checkout currently creates a pending order and displays the business payment number (+233 550 381 372). This is NOT automatic payment verification.

For production:
1. Register for the appropriate MTN MoMo merchant/business API product.
2. Obtain official API credentials and callback/webhook configuration.
3. Keep credentials only in server environment variables.
4. Create a payment request for the exact order amount and unique order reference.
5. Verify provider callback signatures and/or query the provider transaction status server-to-server.
6. Mark an order verified only after authoritative provider confirmation.
7. Release a time-limited download URL only after verification.
8. Handle duplicate callbacks, expiry, cancellation, underpayment, overpayment and refunds.

Never ask customers for their MoMo PIN. Do not treat a screenshot, SMS text supplied by the customer, or manually typed reference as proof of payment.
