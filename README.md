ssh_crypto_policy
======================

This role manages the system-wide crypto-policies on EL9 based systems (RHEL 9, AlmaLinux 9, Rocky Linux 9).
It uses the `update-crypto-policies` command to set the policies. It is based on the [ssh-audit](https://github.com/jtesta/ssh-audit) test tool, which is used to validate the settings.

The role starts with the crypto policy FIPS, but then uses a policy module to adjust some settings to be more secure, yet compliant with CIS benchmarks (except that the crypto is so strong that the feds can't process it).

`ssh-audit` is a tool to audit the security of SSH servers, it only needs an IP address or hostname to run the tests. Its output shows which settings are weak, strong or disabled.

Requirements
------------

- The target system must support `update-crypto-policies` (e.g. RHEL 9, AlmaLinux 9, Rocky Linux 9)
- Ansible 2.16
- Python 3.6 or higher on the target system.
- molecule for testing on a host named almalinux-9 (delegated to you to provide).

Role Variables
--------------

The cryptographic settings are set in `vars/main.yml`. These settings are based on the [ssh-audit security hardening guide](https://www.ssh-audit.com/hardening_guides.html).
There are some settings disabled that are stronger, these are not FIPS compliant. Some settings are considered weak, these are for compatibility.

Example Playbook
----------------

Role is called like this nowadays:

```yaml
---
- hosts: all

  tasks:
    - name: Include the role
      ansible.builtin.include_role:
        name: ssh_crypto_policy
```
