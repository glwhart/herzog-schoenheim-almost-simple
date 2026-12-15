D=/nobackup/autodelete/usr/$USER/hslean; E=/nobackup/autodelete/usr/$USER/cmt2
export ELAN_HOME=$E/elan PATH=$E/elan/bin:$PATH XDG_CACHE_HOME=$D/cache
export SSL_CERT_FILE=/etc/pki/tls/certs/ca-bundle.crt SSL_CERT_DIR=/etc/pki/tls/certs CURL_CA_BUNDLE=/etc/pki/tls/certs/ca-bundle.crt
cd $D/proj && date && elan toolchain install leanprover/lean4:v4.37.0-rc1 2>&1 | tail -1; lean --version
lake exe cache get 2>&1 | tail -6; grep -A6 '"name": "mathlib"' lake-manifest.json | grep '"rev"'; (cd .lake/packages/mathlib && git log -1 --format='mathlib %H'); du -sh .lake; date; echo FETCH_DONE
