#!/bin/zsh
# Release build of Cropwell: tests, universal app (scripts/build.sh), DMG, notarization, staple, optional GitHub release.
# Usage: ./scripts/release.sh 1.0.0 [--github]
# Notarization uses the keychain profile in $NOTARY_PROFILE (default "unstuck-notary", Apple team 96J652ZM6T).
set -euo pipefail
cd "${0:A:h}/.."

VERSION="${1:?Give a version, e.g. ./scripts/release.sh 1.0.0}"
NAME="Cropwell"
IDENTITY="${CROPWELL_IDENTITY:-Developer ID Application: FABIAN FARAZ FARID (96J652ZM6T)}"
NOTARY_PROFILE="${NOTARY_PROFILE:-unstuck-notary}"
APP="build/$NAME.app"
DMG="build/$NAME-$VERSION.dmg"
ZIP="build/$NAME-$VERSION.zip"

swift test >/dev/null
./scripts/build.sh "$VERSION"

STAGE="build/dmg"
rm -rf "$STAGE" "$DMG" "$ZIP"
mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
hdiutil create -volname "$NAME" -srcfolder "$STAGE" -fs HFS+ -format UDZO -ov "$DMG" >/dev/null
rm -rf "$STAGE"
codesign --force --timestamp --sign "$IDENTITY" "$DMG"

xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait
xcrun stapler staple "$DMG"
# The ticket covers the app inside too, so the plain app can be stapled and zipped as well.
xcrun stapler staple "$APP"
ditto -c -k --keepParent "$APP" "$ZIP"
spctl --assess --type open --context context:primary-signature --verbose=2 "$DMG"
spctl --assess --type execute --verbose=2 "$APP"
echo "Done: $DMG ($(du -h "$DMG" | cut -f1)), $ZIP, version $VERSION"

if [[ "${2:-}" == "--github" ]]; then
  NOTES="build/notes-$VERSION.md"
  [[ -f "docs/releases/$VERSION.md" ]] && NOTES="docs/releases/$VERSION.md" || echo "Cropwell $VERSION" > "$NOTES"
  git tag -f "v$VERSION"
  git push -f origin "v$VERSION"
  gh release create "v$VERSION" "$DMG" "$ZIP" --title "Cropwell $VERSION" --notes-file "$NOTES" --latest
fi
