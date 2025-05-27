const functions = require('firebase-functions');
const admin = require('firebase-admin');
const nodemailer = require('nodemailer');

admin.initializeApp();

// Configure your email service (Gmail example)
const transporter = nodemailer.createTransporter({
  service: 'gmail',
  auth: {
    user: functions.config().email.user, // Set using: firebase functions:config:set email.user="your@gmail.com"
    pass: functions.config().email.pass, // Set using: firebase functions:config:set email.pass="your-app-password"
  },
});

// Alternative: Use SendGrid
// const sgMail = require('@sendgrid/mail');
// sgMail.setApiKey(functions.config().sendgrid.key);

// Listen for new documents in the 'mail' collection
exports.sendEmail = functions.firestore
  .document('mail/{mailId}')
  .onCreate(async (snap, context) => {
    const mailData = snap.data();
    const { to, template } = mailData;

    try {
      let emailHtml = '';
      let emailSubject = '';

      // Handle different email templates
      if (template.name === 'password-reset-otp') {
        emailSubject = 'Password Reset - OTP Verification';
        emailHtml = `
          <!DOCTYPE html>
          <html>
          <head>
            <meta charset="utf-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Password Reset OTP</title>
            <style>
              body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
              .container { max-width: 600px; margin: 0 auto; padding: 20px; }
              .header { background-color: #4CAF50; color: white; padding: 20px; text-align: center; }
              .content { padding: 30px 20px; background-color: #f9f9f9; }
              .otp-box { background-color: white; border: 2px dashed #4CAF50; padding: 20px; text-align: center; margin: 20px 0; }
              .otp-code { font-size: 32px; font-weight: bold; color: #4CAF50; letter-spacing: 5px; }
              .footer { padding: 20px; text-align: center; color: #666; font-size: 12px; }
              .warning { color: #ff6b6b; font-weight: bold; }
            </style>
          </head>
          <body>
            <div class="container">
              <div class="header">
                <h1>Password Reset Request</h1>
              </div>

              <div class="content">
                <h2>Hello!</h2>
                <p>You requested to reset your password. Use the OTP below to verify your identity:</p>

                <div class="otp-box">
                  <p>Your OTP Code:</p>
                  <div class="otp-code">${template.data.otp}</div>
                </div>

                <p><strong>Important:</strong></p>
                <ul>
                  <li>This OTP is valid for 10 minutes only</li>
                  <li>Don't share this code with anyone</li>
                  <li>If you didn't request this, please ignore this email</li>
                </ul>

                <p class="warning">This is an automated message, please do not reply.</p>
              </div>

              <div class="footer">
                <p>&copy; 2024 Your App Name. All rights reserved.</p>
                <p>This email was sent to ${to}</p>
              </div>
            </div>
          </body>
          </html>
        `;
      }

      // Send email using Nodemailer
      const mailOptions = {
        from: functions.config().email.user,
        to: to,
        subject: emailSubject,
        html: emailHtml,
      };

      await transporter.sendMail(mailOptions);

      // Update the document to mark as sent
      await snap.ref.update({
        status: 'sent',
        sentAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      console.log('Email sent successfully to:', to);

    } catch (error) {
      console.error('Error sending email:', error);

      // Update the document to mark as failed
      await snap.ref.update({
        status: 'failed',
        error: error.message,
        failedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }
  });

