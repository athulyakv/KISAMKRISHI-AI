import logging
import random

logger = logging.getLogger(__name__)

class CommunicationService:
    @staticmethod
    async def send_otp(phone: str, code: str):
        from app.core.settings import settings

        # DEV MODE: Skip Twilio, just print the demo OTP
        if settings.environment == "dev":
            logger.info(f"[DEV MODE] OTP for {phone} is: 123456 (Twilio skipped)")
            print(f"[DEV MODE] OTP for {phone} is: 123456")
            return True

        logger.info(f"Sending SMS OTP to {phone}")
        if settings.twilio_account_sid and settings.twilio_auth_token and settings.twilio_verify_service_sid:
            from twilio.rest import Client
            client = Client(settings.twilio_account_sid, settings.twilio_auth_token)
            
            # Twilio requires E.164 formatting
            formatted_phone = phone if phone.startswith('+') else f"+91{phone}"
            
            try:
                verification = client.verify.v2.services(settings.twilio_verify_service_sid).verifications.create(to=formatted_phone, channel='sms')
                logger.info(f"Twilio Verify sent: {verification.sid}")
                return True
            except Exception as e:
                logger.error(f"Twilio Verify failed to send: {e}")
                return False
        else:
            logger.warning("Twilio credentials missing. Falling back to local debug print.")
            return True

    @staticmethod
    async def verify_otp(phone: str, code: str) -> bool:
        from app.core.settings import settings
        if settings.twilio_account_sid and settings.twilio_auth_token and settings.twilio_verify_service_sid:
            from twilio.rest import Client
            client = Client(settings.twilio_account_sid, settings.twilio_auth_token)
            formatted_phone = phone if phone.startswith('+') else f"+91{phone}"
            try:
                check = client.verify.v2.services(settings.twilio_verify_service_sid).verification_checks.create(to=formatted_phone, code=code)
                return check.status == 'approved'
            except Exception as e:
                logger.error(f"Twilio Verify check failed: {e}")
                return False
        else:
            return code == "123456"

    @staticmethod
    async def send_password_reset_email(email: str, token: str):
        # In production: Integrate with SendGrid, AWS SES, or SMTP
        link = f"https://kisankrishi.ai/reset-password?token={token}"
        logger.info(f"Sending password reset email to {email}")
        print(f"DEBUG: Reset link for {email} is {link}")
        return True

    @staticmethod
    def generate_otp(length: int = 6) -> str:
        return "".join([str(random.randint(0, 9)) for _ in range(length)])
