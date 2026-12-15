D=/nobackup/autodelete/usr/$USER/menon; E=/nobackup/autodelete/usr/$USER/cmt2
export ELAN_HOME=$E/elan PATH=$E/elan/bin:$PATH XDG_CACHE_HOME=$D/cache
export SSL_CERT_FILE=/etc/pki/tls/certs/ca-bundle.crt SSL_CERT_DIR=/etc/pki/tls/certs CURL_CA_BUNDLE=/etc/pki/tls/certs/ca-bundle.crt
cd $D/repo && git log -1 --format="commit %H"
date; lake exe cache get 2>&1 | tail -8; du -sh .lake; date; echo FETCH2_DONE
