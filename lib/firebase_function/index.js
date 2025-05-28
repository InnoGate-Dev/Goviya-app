<!DOCTYPE html>
<html>
<head>
    <title>Reset Your Password</title>
</head>
<body>
    <h2>Reset Your Password</h2>
    <p>Hi there,</p>
    <p>You requested to reset your password for your account associated with {{email}}.</p>
    <p>Click the button below to reset your password:</p>
    <a href="{{resetUrl}}" style="background-color: #4CAF50; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px;">Reset Password</a>
    <p>Or copy and paste this link in your browser:</p>
    <p>{{resetUrl}}</p>
    <p>This link will expire in {{expiryHours}} hour(s).</p>
    <p>If you didn't request this, please ignore this email.</p>
</body>
</html>