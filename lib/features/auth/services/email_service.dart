import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import '../../../core/constants/app_constants.dart';

class EmailService {
  Future<void> sendOtpEmail(String recipientEmail, String otpCode) async {
    // Check if configuration is set
    if (AppConstants.smtpUsername == 'your-email@gmail.com' ||
        AppConstants.smtpPassword == 'your-app-password') {
      throw Exception(
        'Kredensial SMTP belum dikonfigurasi di AppConstants.\n\n'
        'Harap buka file lib/core/constants/app_constants.dart dan masukkan email serta password aplikasi SMTP Anda.'
      );
    }

    // Configure SMTP server
    // Standard SMTP client config
    final smtpServer = SmtpServer(
      AppConstants.smtpHost,
      port: AppConstants.smtpPort,
      ssl: AppConstants.smtpPort == 465, // SSL for 465, STARTTLS for 587/others
      username: AppConstants.smtpUsername,
      password: AppConstants.smtpPassword,
    );

    // Create the message content
    final message = Message()
      ..from = const Address(AppConstants.smtpUsername, AppConstants.smtpSenderName)
      ..recipients.add(recipientEmail)
      ..subject = 'Kode Verifikasi Reset Password - MontirGo'
      ..html = '''
        <div style="font-family: 'Poppins', sans-serif; max-width: 600px; margin: 0 auto; padding: 28px; border: 1px solid #e2e8f0; border-radius: 16px; background-color: #ffffff; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05);">
          <div style="text-align: center; margin-bottom: 24px;">
            <h2 style="color: #0B2545; font-size: 24px; margin: 0; font-weight: 700;">Montir<span style="color: #1323B1;">Go</span></h2>
            <p style="color: #64748b; font-size: 14px; margin-top: 4px;">Solusi Layanan Montir & Bengkel Terdekat</p>
          </div>
          <hr style="border: 0; border-top: 1px solid #e2e8f0; margin-bottom: 24px;" />
          <p style="font-size: 15px; color: #334155; line-height: 1.6;">Halo,</p>
          <p style="font-size: 15px; color: #334155; line-height: 1.6;">Kami menerima permintaan untuk melakukan reset password akun MontirGo Anda. Gunakan kode verifikasi di bawah ini untuk melanjutkan proses reset:</p>
          
          <div style="background-color: #f8fafc; border-radius: 12px; padding: 20px; margin: 28px 0; text-align: center; border: 1px dashed #cbd5e1;">
            <p style="font-size: 14px; margin: 0 0 10px 0; color: #64748b; font-weight: 500;">KODE VERIFIKASI (OTP)</p>
            <h1 style="font-size: 38px; margin: 0; letter-spacing: 6px; color: #1323B1; font-weight: 800;">$otpCode</h1>
            <p style="font-size: 12px; margin: 10px 0 0 0; color: #94a3b8;">Berlaku selama 10 menit. Jangan berikan kode ini kepada siapa pun.</p>
          </div>
          
          <p style="font-size: 14px; color: #64748b; line-height: 1.6;">Jika Anda tidak meminta reset password ini, Anda dapat mengabaikan email ini dengan aman. Keamanan akun Anda tetap terjaga.</p>
          <hr style="border: 0; border-top: 1px solid #e2e8f0; margin: 24px 0;" />
          <p style="font-size: 11px; color: #94a3b8; text-align: center; margin: 0;">Email ini dikirim secara otomatis oleh sistem MontirGo. Harap tidak membalas email ini.</p>
        </div>
      ''';

    try {
      await send(message, smtpServer);
    } catch (e) {
      throw Exception('Gagal mengirim email reset: ${e.toString()}');
    }
  }
}
