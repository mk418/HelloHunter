#!/usr/bin/env bash
set -euo pipefail

tag="${1:?usage: changelog.sh <tag> [output-file]}"
out="${2:-CHANGELOG.md}"
project="HelloHunter"
repo_url="${GITHUB_SERVER_URL:-https://github.com}/${GITHUB_REPOSITORY:-mk418/HelloHunter}"
previous=$(git describe --tags --abbrev=0 "${tag}^" 2>/dev/null || true)

if [ -n "$previous" ]; then
	range="${previous}..${tag}"
	links="[Full Changelog](${repo_url}/compare/${previous}...${tag}) [Previous Releases](${repo_url}/releases)"
else
	range="$tag"
	links="[Full Changelog](${repo_url}/commits/${tag})"
fi

date=$(TZ=UTC git log -1 --format=%cd --date=format-local:%Y-%m-%d "$tag")
{
	echo "# ${project}"
	echo
	echo "## [${tag}](${repo_url}/tree/${tag}) (${date})"
	echo "$links"
	echo
} > "$out"

git log "$range" --pretty=format:"###%B" | perl -ne '
	BEGIN { $trailer = qr/^(?:Co-authored-by|Signed-off-by|Co-committed-by|Reviewed-by|Acked-by|Tested-by|Helped-by|Reported-by|Suggested-by):\s/i; }
	chomp; next if /$trailer/; $_ = "    " . $_; s/^ *$//; s/^    ###/- /; $_ .= "  ";
	my ($rest, $esc) = ($_, "");
	while (length $rest) {
		if ($rest =~ s/^(`[^`]*`)//) { $esc .= $1 }
		elsif ($rest =~ s/^([^`_]+)//) { $esc .= $1 }
		elsif ($rest =~ s/^_//) { $esc .= "\\_" }
		else { $rest =~ s/^(.)//; $esc .= $1 }
	}
	$_ = $esc; s/\[ci skip\]//g; s/\[skip ci\]//g;
	next if /git-svn-id:/; next if /^\s*This reverts commit [0-9a-f]{40}\.\s*$/; next if /^\s*$/;
	print "$_\n";
' >> "$out"
