set export

[default]
_default:
  @just --list

required := "sops age"
optional := "age-plugin-se age-plugin-yubikey yq"

[private]
_check cmd:
  @command -v {{cmd}} >/dev/null || (>&2 echo "Error: {{cmd}} not found" && exit 1)

# check dependencies
doctor:
  #!/usr/bin/env bash
  required_missing=0

  for cmd in {{required}}; do
    just _check "$cmd" 2>/dev/null
    if [ $? -ne 0 ]; then
      echo "required missing: $cmd"
      required_missing=1
    else
      echo "required present: $cmd"
    fi
  done

  for cmd in {{optional}}; do
    just _check "$cmd" 2>/dev/null
    if [ $? -ne 0 ]; then
      echo "optional missing: $cmd"
    else
      echo "optional present: $cmd"
    fi
  done

  exit $required_missing 

# Secrets Management on version control with SOPS #############################
# Contact our security team and provide an AGE recipient (age1...) to get
# onboarded into the .sops.yaml file.
# For creating AGE keys:
# * MacOS Secure Enclave:
#   ```
#   $ age-plugin-se keygen -o key.txt
#   $ age-plugin-se recipient key.txt
#   ```
# * YubiKey (hardware-backed key):
#   ```
#   $ age-plugin-yubikey -generate
#   $ age-plugin-yubikey -list | grep recipient | awk '{print $2}'
#   ```
# * Generic AGE key:
#   ```
#   $ age-keygen -o key.txt
#   $ grep "^# public key:" key.txt | cut -d' ' -f4
#   # Store `key.txt` securely and don't commit it
#   ```

secret_file := '.env.enc'

onboard:
	@read -p "AGE Recipient (age1...): " RECIPIENT; \
	sops add-recipient "$$RECIPIENT"; \
	SOPS_AGE_KEY_FILE=$${SOPS_AGE_KEY_FILE:-} sops updatekeys -y {{secret_file}}

# Edits the encrypted file
edit:
    just sops $(secret_file)

# Decrypts to .env
decrypt:
    just sops -d $(secret_file)

