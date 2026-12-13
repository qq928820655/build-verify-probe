echo "--- tools"
printf 'bash=%s curl=%s openssl=%s python3=%s timeout=%s\n' "$(command -v bash)" "$(command -v curl)" "$(command -v openssl)" "$(command -v python3)" "$(command -v timeout)"
echo "--- mail tls"
t() {
  printf -- "--- tls %s:%s : " "$1" "$2"
  if timeout 10 openssl s_client -connect "$1:$2" -servername "$1" </dev/null 2>&1 | grep -aq 'BEGIN CERTIFICATE'; then echo TLS_OK; else echo TLS_FAIL; fi
}
t mail.pyrosec.gg 993
t mail.pyrosec.gg 465
t mail.pyrosec.gg 587
im() {
  printf -- "\n=== imap %s %s\n" "$1" "$2"
  timeout 25 openssl s_client -connect "$1:993" -servername "$1" -quiet 2>&1 <<EOF
a1 LOGIN $2 $3
a2 SELECT INBOX
a3 FETCH 1:5 (BODY.PEEK[HEADER.FIELDS (SUBJECT FROM DATE)])
a4 LOGOUT
EOF
  echo "=== imap_end"
}
im mail.pyrosec.gg rwp@pyrosec.gg FTEH71NKEo5xUbtMElZm
im mail.pyrosec.gg admin@ghostranger.ltd 9OlENNztFuhmBKa
im mail.pyrosec.gg legal@ghostranger.ltd Ev8ZTYeDGR8p3ni
im mail.pyrosec.gg admin E6qIaNNGJZPcCSV88Dzakg6c
