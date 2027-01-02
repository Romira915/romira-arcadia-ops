#!/usr/bin/env bash
# Build pg_bigm in a throwaway Ubuntu container and leave only the files to install in /out.
# Usage: build-pg-bigm.sh <PostgreSQL major version> <pg_bigm tag> <SHA-256 of the source archive>
set -euo pipefail
major=$1 tag=$2 sha256=$3
export DEBIAN_FRONTEND=noninteractive
apt-get -qq update
apt-get -qq install -y --no-install-recommends ca-certificates curl postgresql-common > /dev/null
/usr/share/postgresql-common/pgdg/apt.postgresql.org.sh -y > /dev/null
apt-get -qq install -y --no-install-recommends build-essential libicu-dev "postgresql-server-dev-$major" > /dev/null
curl -fsSL "https://github.com/pgbigm/pg_bigm/archive/refs/tags/$tag.tar.gz" -o /tmp/pg_bigm.tar.gz
echo "$sha256  /tmp/pg_bigm.tar.gz" | sha256sum --check --quiet
mkdir /tmp/pg_bigm
tar -xzf /tmp/pg_bigm.tar.gz -C /tmp/pg_bigm --strip-components=1
pgxs=(make -C /tmp/pg_bigm USE_PGXS=1 "PG_CONFIG=/usr/lib/postgresql/$major/bin/pg_config")
"${pgxs[@]}"
"${pgxs[@]}" DESTDIR=/tmp/installed install
cp "/tmp/installed/usr/lib/postgresql/$major/lib/pg_bigm.so" /out/
mkdir -p /out/extension
cp "/tmp/installed/usr/share/postgresql/$major/extension/"pg_bigm* /out/extension/
