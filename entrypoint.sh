#!/bin/ash

set -eo pipefail

if [ $(echo ${GITHUB_REPOSITORY} | wc -c) -eq 1 ] ; then
  echo -e "\033[31mRepository cannot be empty\033[0m"
  exit 1
fi

if [ $(echo ${INPUT_MILESTONE} | wc -c) -eq 1 ] ; then
  echo -e "\033[31mMilestone cannot be empty\033[0m"
  exit 1
fi

echo "Creating changelog for:"
echo "User: $(echo "${GITHUB_REPOSITORY}" | cut -d "/" -f1)"
echo "Repository: ${GITHUB_REPOSITORY##*/}"
echo "Milestone: ${INPUT_MILESTONE}"

if [ $(echo ${INPUT_LABELS} | wc -c) -eq 1 ] ; then
  echo "<?php declare(strict_types=1); return ['changelog-generator' => (new ChangelogGenerator\ChangelogConfig())->setGitHubCredentials(new ChangelogGenerator\GitHubOAuthToken('${GITHUB_TOKEN}')),];" > /workdir/config.php
else
  echo "<?php declare(strict_types=1); return ['changelog-generator' => (new ChangelogGenerator\ChangelogConfig())->setGitHubCredentials(new ChangelogGenerator\GitHubOAuthToken('${GITHUB_TOKEN}'))->setLabels(explode(',', '${INPUT_LABELS}')),];" > /workdir/config.php
fi

# PHP prints notices to stdout by default, which would put them in the changelog output
changelog=$(php -d display_errors=stderr /workdir/vendor/bin/changelog-generator generate --config=/workdir/config.php --user="$(echo "${GITHUB_REPOSITORY}" | cut -d "/" -f1)" --repository="${GITHUB_REPOSITORY##*/}" --milestone="${INPUT_MILESTONE}" -vvv)

echo "Changelog generated:"
echo "${changelog}"

delimiter="$(openssl rand -hex 8)"
echo "changelog<<${delimiter}" >> "${GITHUB_OUTPUT}"
echo "$changelog" >> "${GITHUB_OUTPUT}"
echo "${delimiter}" >> "${GITHUB_OUTPUT}"
