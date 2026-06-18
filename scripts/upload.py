"""
Popcorn Series - Video Upload Script

Uploads video files to Telegram channel and generates JSON feed.

Usage:
    python upload.py --channel "@your_channel" --input "./videos" --output "./feed.json"

Requirements:
    pip install telethon
    cp .env.example .env  # fill in your API credentials
"""

import os
import json
import asyncio
import argparse
from pathlib import Path
from datetime import timedelta

from telethon import TelegramClient
from telethon.tl.types import MessageMediaDocument

# Default config
API_ID = os.getenv("TG_API_ID", "")
API_HASH = os.getenv("TG_API_HASH", "")
BOT_TOKEN = os.getenv("TG_BOT_TOKEN", "")
SESSION_NAME = "upload_session"


def parse_duration(filename: str) -> str | None:
    """Try to extract duration from filename format: name_DUR_1m30s.mp4"""
    import re
    match = re.search(r'_DUR_(\d+)m(\d+)s', filename)
    if match:
        return f"{match.group(1)}:{match.group(2)}"
    return None


def natural_sort_key(s: str) -> list:
    """Natural sort for filenames (episode_1, episode_2, ..., episode_10)"""
    import re
    return [int(c) if c.isdigit() else c.lower() for c in re.split(r'(\d+)', s)]


async def upload_series(
    client: TelegramClient,
    channel: str,
    input_dir: Path,
    series_id: str,
    series_title: str,
    cover_url: str | None = None,
    description: str | None = None,
) -> dict:
    """Upload all videos in a directory as a series."""

    entity = await client.get_entity(channel)
    video_files = sorted(
        [f for f in input_dir.iterdir() if f.suffix.lower() in ('.mp4', '.mkv', '.avi', '.mov', '.webm')],
        key=lambda x: natural_sort_key(x.name)
    )

    if not video_files:
        print(f"  ⚠ No video files found in {input_dir}")
        return {"id": series_id, "title": series_title, "episodes": []}

    print(f"  📤 Uploading {len(video_files)} episodes to {channel}...")
    episodes = []

    for i, video_file in enumerate(video_files, 1):
        print(f"    [{i}/{len(video_files)}] {video_file.name}...", end=" ")

        try:
            msg = await client.send_file(
                entity,
                str(video_file),
                caption=f"{series_title} - Tập {i}",
                supports_streaming=True,
                progress_callback=lambda sent, total: None,
            )

            # Get file_id from the message
            if msg.media and isinstance(msg.media, MessageMediaDocument):
                file_id = msg.media.document.id
                duration = parse_duration(video_file.name)

                episodes.append({
                    "num": i,
                    "title": f"Tập {i}",
                    "url": str(file_id),  # file_id, app will proxy through CF Worker
                    "duration": duration or "",
                })
                print(f"✅ (file_id: {file_id})")
            else:
                print("❌ No media in response")

        except Exception as e:
            print(f"❌ Error: {e}")

        # Small delay to avoid rate limiting
        await asyncio.sleep(1)

    return {
        "id": series_id,
        "title": series_title,
        "cover": cover_url or "",
        "description": description or "",
        "episodes": episodes,
    }


async def main():
    parser = argparse.ArgumentParser(description="Upload videos to Telegram and generate JSON feed")
    parser.add_argument("--channel", required=True, help="Telegram channel (e.g., @your_channel)")
    parser.add_argument("--input", required=True, help="Input directory containing series folders")
    parser.add_argument("--output", default="feed.json", help="Output JSON file path")
    parser.add_argument("--title", default="Popcorn Series", help="Feed title")
    parser.add_argument("--api-id", help="Telegram API ID (or set TG_API_ID env)")
    parser.add_argument("--api-hash", help="Telegram API hash (or set TG_API_HASH env)")
    args = parser.parse_args()

    api_id = int(args.api_id or API_ID)
    api_hash = args.api_hash or API_HASH

    if not api_id or not api_hash:
        print("Error: Need Telegram API ID and hash. Set env vars or pass --api-id/--api-hash")
        print("Get credentials at https://my.telegram.org/apps")
        sys.exit(1)

    input_path = Path(args.input)
    if not input_path.exists() or not input_path.is_dir():
        print(f"Error: Input directory '{args.input}' not found")
        sys.exit(1)

    client = TelegramClient(SESSION_NAME, api_id, api_hash)

    async with client:
        print(f"🔑 Logging in... (first time will ask for phone number)")
        await client.start()

        series_list = []

        # Each subdirectory = one series
        series_dirs = sorted(
            [d for d in input_path.iterdir() if d.is_dir()],
            key=lambda x: x.name
        )

        if not series_dirs:
            print(f"No subdirectories found in {input_path}")
            print("Expected structure:")
            print(f"  {input_path}/")
            print(f"    series_1_name/")
            print(f"      episode_01.mp4")
            print(f"      episode_02.mp4")
            print(f"    series_2_name/")
            print(f"      episode_01.mp4")
            sys.exit(1)

        for series_dir in series_dirs:
            series_id = series_dir.name.lower().replace(" ", "_").replace("-", "_")
            series_title = series_dir.name.replace("_", " ").title()
            print(f"\n📁 Series: {series_title}")

            series = await upload_series(
                client=client,
                channel=args.channel,
                input_dir=series_dir,
                series_id=series_id,
                series_title=series_title,
            )
            if series["episodes"]:
                series_list.append(series)

        # Generate JSON feed
        feed = {
            "title": args.title,
            "version": 1,
            "updated": asyncio.to_thread(lambda: __import__('datetime').datetime.now().isoformat()),
            "series": series_list,
        }

        # Write output
        output_path = Path(args.output)
        with open(output_path, "w", encoding="utf-8") as f:
            json.dump(feed, f, ensure_ascii=False, indent=2)

        print(f"\n✅ Done! Feed saved to {output_path}")
        print(f"   Total series: {len(series_list)}")
        total_eps = sum(len(s["episodes"]) for s in series_list)
        print(f"   Total episodes: {total_eps}")
        print(f"\n📋 Upload this JSON to GitHub Raw and paste the URL in the app!")


if __name__ == "__main__":
    import sys
    asyncio.run(main())
