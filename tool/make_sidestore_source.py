#!/usr/bin/env python3
"""Writes the Osound source for SideStore / AltStore (iOS).

Run by GitHub Actions for each release; the file is attached to the release
as osound-sidestore.json, so the address
https://github.com/On55db-F/Osound/releases/latest/download/osound-sidestore.json
always serves the latest one. SideStore reads it to list Osound, offer its
updates and refresh it.

Format: AltStore source (v2), as also read by SideStore. The legacy
top-level version fields are kept for older SideStore versions.

Usage: make_sidestore_source.py VERSION IPA_PATH NOTES_PATH OUTPUT_PATH
"""

import datetime
import json
import os
import re
import sys

REPO = "https://github.com/On55db-F/Osound"
RAW = "https://raw.githubusercontent.com/On55db-F/Osound/main"


def plain(markdown: str) -> str:
    """Release notes as plain text (SideStore shows them as is)."""
    text = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", markdown)
    text = text.replace("**", "").replace("`", "")
    text = re.sub(r"^#+\s*", "", text, flags=re.M)
    text = re.sub(r"^(\s*)[-*] ", r"\1• ", text, flags=re.M)
    return text.strip()[:4000]


def main() -> None:
    version, ipa, notes_path, output = sys.argv[1:5]
    size = os.path.getsize(ipa)
    with open(notes_path, encoding="utf-8") as f:
        notes = plain(f.read())
    now = datetime.datetime.now(datetime.timezone.utc)
    date = now.strftime("%Y-%m-%dT%H:%M:%SZ")
    url = f"{REPO}/releases/download/v{version}/{os.path.basename(ipa)}"

    source = {
        "name": "Osound",
        "identifier": "org.osound.source",
        "sourceURL": f"{REPO}/releases/latest/download/osound-sidestore.json",
        "subtitle": "Free music streaming, no ads, no tracking.",
        "website": REPO,
        "tintColor": "2BD9A0",
        "iconURL": f"{RAW}/ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png",
        "apps": [
            {
                "name": "Osound",
                "bundleIdentifier": "org.osound.osound",
                "developerName": "On55db",
                "subtitle": "Free music streaming, no ads, no tracking.",
                "localizedDescription": (
                    "Open-source music app: search any song, build playlists "
                    "and listen in the background, without an account, ads or "
                    "tracking, built to save battery. iOS pre-release (same "
                    "features as Android). The app is in French."
                ),
                "iconURL": f"{RAW}/ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png",
                "tintColor": "2BD9A0",
                "beta": True,
                "screenshotURLs": [],
                "versions": [
                    {
                        "version": version,
                        "date": date,
                        "localizedDescription": notes,
                        "downloadURL": url,
                        "size": size,
                        "minOSVersion": "15.0",
                    }
                ],
                # Legacy fields (older SideStore / AltStore versions).
                "version": version,
                "versionDate": date,
                "versionDescription": notes,
                "downloadURL": url,
                "size": size,
            }
        ],
        "news": [],
    }
    with open(output, "w", encoding="utf-8") as f:
        json.dump(source, f, ensure_ascii=False, indent=2)
        f.write("\n")


if __name__ == "__main__":
    main()
