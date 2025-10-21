# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is an Ansible role (`bbaassssiiee.ssh_crypto_policy`) that manages system-wide crypto policies on Enterprise Linux 9 systems (RHEL 9, AlmaLinux 9, Rocky Linux 9). It uses ssh-audit to validate SSH security settings and enforces FIPS-based crypto policies with custom policy modules for enhanced security.

**Key Goal**: Set crypto policies stronger than FIPS:OSPP by using a custom `SSH` policy module that disables weak algorithms while maintaining CIS benchmark compliance.

## Requirements

- Target systems must support `update-crypto-policies` (EL9 only)
- Ansible 2.16+
- Python 3.6+ on target systems
- ssh-audit tool (specified in requirements.txt)
- Molecule testing requires a host named `almalinux-9`

## Testing Commands

### Molecule Testing
```bash
# Full test sequence (destroy, syntax, create, prepare, converge, idempotence, verify, destroy)
molecule test

# Quick converge without full cycle
molecule converge

# Run verification only
molecule verify
```

The molecule configuration uses a delegated driver - you must provide the `almalinux-9` host in the inventory.

### Manual Role Testing
```bash
# Run against specific hosts
ansible-playbook -i inventory playbook.yml

# Test with verification enabled
ansible-playbook -i inventory playbook.yml -e verify_state=true
```

## Architecture

### State-Based Task Flow
The role uses a state pattern controlled by `desired_state` (default: `present`):

1. `tasks/main.yml` - Entry point that includes the appropriate state file
2. `tasks/present.yml` - Installs and configures crypto policies
3. `tasks/absent.yml` - Removes crypto policy configuration
4. `tasks/verify.yml` - Validates installation (runs when `verify_state=true`)

### Two-Layer Crypto Policy System

**Layer 1: Base Policy with Module**
- Base policy: `FIPS` (defined in `vars/main.yml` as `ssh_crypto_policy`)
- Policy module: `SSH` (defined as `ssh_crypto_policy_module`)
- Combined as: `FIPS:SSH`
- Module template: `templates/SSH.pmod`

**Layer 2: Direct SSH Server Configuration**
- Template: `templates/opensshserver.config.j2`
- Deployed to: `/etc/crypto-policies/back-ends/opensshserver.config`
- Uses variables from `vars/main.yml`: `ssh_crypto_ciphers`, `ssh_crypto_hmacs`, `ssh_crypto_kex`, etc.

### Critical Handler Chain
When crypto policies change, handlers execute in sequence:
1. `Apply crypto policy` - Runs reload script
2. `Restart sshd` - Triggers config validation
3. `Check sshd configuration` - Validates with `sshd -t`
4. `Restart sshd - after config check` - Only restarts if config is valid

This prevents locking yourself out of SSH.

## Key Variables

**In `vars/main.yml`** (role-level defaults):
- `ssh_crypto_policy`: Base policy name (FIPS)
- `ssh_crypto_policy_module`: Policy module name (SSH)
- `ssh_crypto_ciphers`, `ssh_crypto_hmacs`, `ssh_crypto_kex`, `ssh_crypto_host_key_algos`, `ssh_crypto_pubkey_types`: Algorithm lists ordered by strength

**In `defaults/main.yml`** (user-overridable):
- `desired_state`: present or absent
- `verify_state`: Enable/disable verification tasks
- `min_dh_size`: Minimum Diffie-Hellman moduli size (3072)

### SSH.pmod Policy Module
The custom policy module (`templates/SSH.pmod`):
- Disables SHA1: `hash = -SHA1`, `sign = -*-SHA1`
- Disables weak MAC algorithms: `mac@SSH = -HMAC-SHA1`
- Disables weak DH groups: `group@SSH = -FFDHE-2048 -SECP256R1 -SECP384R1 -SECP521R1`
- Disables CBC ciphers: `cipher@SSH = -*-CBC`
- Disables arbitrary DH groups: `arbitrary_dh_groups = 0`
- Sets minimum sizes: `min_rsa_size = 2048`, `min_dh_size = 3072`
- Enforces ETM: `etm@SSH = DISABLE_NON_ETM`

Some strong algorithms are commented out in vars because they're not FIPS-compliant (e.g., `chacha20-poly1305@openssh.com`).

## Special Handling

### ECDSA Key Removal
When using the SSH module, the role:
1. Masks `sshd-keygen@ecdsa.service`
2. Removes ECDSA HostKey line from sshd_config
3. Deletes `/etc/ssh/ssh_host_ecdsa_key`

### Entropy Management
The role ensures strong SSH client entropy by deploying profile scripts (`cc-ssh-strong-rng.sh` and `.csh`) to `/etc/profile.d/`.

### Idempotency Checks
The role queries current policy with `update-crypto-policies --show` and only applies changes when the current policy differs from the desired state.
