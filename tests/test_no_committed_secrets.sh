#!/usr/bin/env bash
# MWIKI-1: secrets must not be committed; they must come from env / a k8s Secret.
# Never prints a secret value: only file and kind.
fail=0
bad() { echo "FAIL: $1"; fail=1; }

# Dockerfile: no literal DB root password baked into the image
grep -Eiq '^[[:space:]]*(ENV|ARG)[[:space:]]+MYSQL_ROOT_PASSWORD[[:space:]]*=?[[:space:]]*[^[:space:]$]' dockerimages/mariadb-wiki/Dockerfile \
  && bad "dockerimages/mariadb-wiki/Dockerfile: DB root password literal"

# LocalSettings.php: each value must be read via getenv(), not a literal
for kind in wgDBpassword wgSecretKey wgUpgradeKey; do
  line=$(grep -E "^[[:space:]]*\\\$$kind[[:space:]]*=" k8/base/LocalSettings.php | head -1)
  [[ "$line" == *getenv* ]] || bad "k8/base/LocalSettings.php: \$$kind is not read from getenv()"
done

# secret.yaml: no literal MYSQL_ROOT_PASSWORD value committed
if [ -f k8/base/secret.yaml ]; then
  grep -Eq '^[[:space:]]*MYSQL_ROOT_PASSWORD:[[:space:]]*[^[:space:]#]' k8/base/secret.yaml \
    && bad "k8/base/secret.yaml: MYSQL_ROOT_PASSWORD literal"
fi

[ $fail -eq 0 ] && echo "PASS"
exit $fail
