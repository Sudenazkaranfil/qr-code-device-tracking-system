"""Generate one QR code per device. Each QR code opens /cihaz/<device_id> on the deployed app.

Usage:
    python generate_qr.py                                   # 58 devices, default URL
    python generate_qr.py --base-url https://your-app.onrender.com/cihaz --count 10
"""
import argparse
import os

import qrcode
from dotenv import load_dotenv

load_dotenv()

DEFAULT_BASE_URL = "https://kuyam-cihaz-takip.onrender.com/cihaz"


def main() -> None:
    parser = argparse.ArgumentParser(description="Generate device QR codes.")
    parser.add_argument("--base-url", default=os.getenv("QR_BASE_URL", DEFAULT_BASE_URL),
                        help="URL prefix of the device page (default: QR_BASE_URL or the KUYAM deployment)")
    parser.add_argument("--count", type=int, default=58, help="Number of devices, ids 1..N (default: 58)")
    parser.add_argument("--out", default="qr_codes", help="Output folder (default: qr_codes)")
    args = parser.parse_args()

    os.makedirs(args.out, exist_ok=True)
    for device_id in range(1, args.count + 1):
        url = f"{args.base_url.rstrip('/')}/{device_id}"
        qrcode.make(url).save(os.path.join(args.out, f"{device_id}.png"))  # file name = device id

    print(f"Generated {args.count} QR codes in {args.out}/ (e.g. {args.base_url.rstrip('/')}/1)")


if __name__ == "__main__":
    main()
