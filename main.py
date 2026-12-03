import os
import sys


def main():
    # مسیر ماژول تنظیمات را تعیین می‌کند، مگر اینکه قبلاً در محیط مشخص شده باشد.
    os.environ.setdefault("APP_SETTINGS", "config.settings")

    try:
        # موتور برنامه پس از تعیین مسیر تنظیمات بارگذاری می‌شود.
        from core.engine import get_application
    except ImportError as e:
        # خطای بارگذاری را با پیام واضح‌تر و با حفظ علت اصلی گزارش می‌کند.
        raise ImportError("Failed to load App Engine.") from e
    # آرگومان‌های خط فرمان را به برنامه می‌دهد و کد خروج آن را به سیستم برمی‌گرداند.
    sys.exit(get_application(sys.argv))


# برنامه فقط هنگام اجرای مستقیم این فایل شروع می‌شود، نه هنگام وارد کردن آن.
if __name__ == "__main__":
    main()
