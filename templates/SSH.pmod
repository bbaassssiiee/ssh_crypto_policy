# https://access.redhat.com/articles/3642912
# https://gitlab.com/redhat-crypto/fedora-crypto-policies
# This is a stricter policy than FIPS:OSPP
# message authentication code algorithms
mac@SSH = -HMAC-SHA1

# key exchange algorithms
key_exchange = ECDHE RSA DHE DHE-RSA PSK DHE-PSK ECDHE-PSK ECDHE-GSS DHE-GSS
# Disable weak DH groups and NIST curves
group@SSH = -FFDHE-2048 -SECP256R1 -SECP384R1 -SECP521R1
# Disabled diffie-hellman-group-exchange-sha256, enable for CIS-CAT Pro audit tool
# doesn't disable diffie-hellman-group14-sha256
arbitrary_dh_groups = 0

hash = -SHA1
sign = -*-SHA1
sha1_in_certs = 0
sign@SSH = -*-SHA1 +EDDSA-ED25519

min_rsa_size = 2048
min_dh_size = 3072

# encryption algorithms (ciphers)
cipher@SSH = -*-CBC -CHACHA20-POLY1305 -AES*-GCM

ssh_certs = 1
# https://gitlab.com/redhat-crypto/fedora-crypto-policies/-/issues/48
# doesn't disable hmac-sha2-256 and hmac-sha2-512
etm@SSH = DISABLE_NON_ETM
