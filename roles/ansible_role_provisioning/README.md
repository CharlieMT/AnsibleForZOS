# Ansible Project UAT: Provisioning Role

## Synopsis

This Ansible Role is responsible for provisioning actions in User IDs and Groups.

Following are the systems supported. For more information about the provisioning actions of each system check the docs links below.

- [DB2](./docs/db2.md)
- [HACMP](./docs/hacmp.md)
- [MSSQL](./docs/mssql.md)
- [NETWORK (ASA, IOS, IOSXR, NXOS)](./docs/network.md)
- [ORACLE](./docs/oracle.md)
- [RACF](./docs/racf.md)
- [STORAGE](./docs/storage.md)
- [TSM](./docs/tsm.md)
- [UNIX (AIX / LINUX / SOLARIS / HP-UX)](./docs/unix.md)
- [VIOS](./docs/vios.md)
- [VMWARE](./docs/vmware.md)
- [WINDOWS (LOCAL / DOMAIN)](./docs/windows.md)

Supported provisioning actions for each system:

| | DB2 | HACMP | MSSQL | NETWORK | ORACLE | RACF | STORAGE | TSM | UNIX | VIOS | VMWARE | WINDOWS |
| :--- | :---| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| add_group          | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| create_group       | ❌ | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ | ❌ | ✅ | ✅ |
| create_user        | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| delete_group       | ❌ | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ | ❌ | ✅ | ✅ |
| disable_user       | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | ✅ | ✅ | ✅ | ❌ | ✅ |
| enable_user        | ❌ | ✅ | ✅ | ❌ | ❌ | ✅ | ❌ | ✅ | ✅ | ✅ | ❌ | ✅ |
| label_user         | ❌ | ✅ | ❌ | ❌ | ❌ | ✅ | ❌ | ❌ | ✅ | ✅ | ✅ | ✅ |
| remove_group       | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| remove_user        | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| reset_app_password | ❌ | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ | ✅ | ✅ | ✅ | ✅ |
| reset_password     | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| unlock_user        | ✅ | ✅ | ✅ | ❌ | ✅ | ❌ | ❌ | ✅ | ✅ | ✅ | ❌ | ✅ |

- `add_group` - To add a group / privilege / role to the user.
- `create_group` - To create a new group in the system.
- `create_user` - To create a new user ID in the system.
- `delete_group` - To delete a group from the system.
- `disable_user` - To disable the user and prevent it from log in.
- `enable_user` - To enable the user and allow log in.
- `label_user` - To modify the user ID label attributes.
- `remove_group` - To remove a group / privilege / role from the user.
- `remove_user` - To remove the user from the system.
- `reset_app_password` - To reset the password for application user.
- `reset_password` - To reset the password for user.
- `unlock_user` - To unlock the user and allow log in.

<br>

## Variables

For variables related to specific systems, refer to:

- [DB2](./docs/db2.md#variables)
- [HACMP](./docs/hacmp.md#variables)
- [MSSQL](./docs/mssql.md#variables)
- [NETWORK (ASA, IOS, IOSXR, NXOS)](./docs/network.md#variables)
- [ORACLE](./docs/oracle.md#variables)
- [RACF](./docs/racf.md#variables)
- [STORAGE](./docs/storage.md#variables)
- [TSM](./docs/tsm.md#variables)
- [UNIX (AIX / LINUX / SOLARIS / HP-UX)](./docs/unix.md#variables)
- [VIOS](./docs/vios.md#variables)
- [VMWARE](./docs/vmware.md#variables)
- [WINDOWS (LOCAL / DOMAIN)](./docs/windows.md#variables)

<br>

## Results from execution

For results from execution of specific systems, refer to:

- [DB2](./docs/db2.md##results-from-execution)
- [HACMP](./docs/hacmp.md#results-from-execution)
- [MSSQL](./docs/mssql.md#results-from-execution)
- [NETWORK (ASA, IOS, IOSXR, NXOS)](./docs/network.md#results-from-execution)
- [ORACLE](./docs/oracle.md#results-from-execution)
- [RACF](./docs/racf.md#results-from-execution)
- [STORAGE](./docs/storage.md#results-from-execution)
- [TSM](./docs/tsm.md#results-from-execution)
- [UNIX (AIX / LINUX / SOLARIS / HP-UX)](./docs/unix.md#results-from-execution)
- [VIOS](./docs/vios.md#results-from-execution)
- [VMWARE](./docs/vmware.md#results-from-execution)
- [WINDOWS (LOCAL / DOMAIN)](./docs/windows.md#results-from-execution)

<br>

## Procedure

The Ansible Role is responsible for provisioning actions in User IDs and Groups.

Following are the systems supported. For more information about the provisioning actions of each system check the docs links below.

- [DB2](./docs/db2.md)
- [HACMP](./docs/hacmp.md)
- [MSSQL](./docs/mssql.md)
- [NETWORK (ASA, IOS, IOSXR, NXOS)](./docs/network.md)
- [ORACLE](./docs/oracle.md)
- [RACF](./docs/racf.md)
- [STORAGE](./docs/storage.md)
- [TSM](./docs/tsm.md)
- [UNIX (AIX / LINUX / SOLARIS / HP-UX)](./docs/unix.md)
- [VIOS](./docs/vios.md)
- [VMWARE](./docs/vmware.md)
- [WINDOWS (LOCAL / DOMAIN)](./docs/windows.md)

<br>

## Examples

For examples related to specific systems, refer to:

- [DB2](./docs/db2.md#examples)
- [HACMP](./docs/hacmp.md#examples)
- [MSSQL](./docs/mssql.md#examples)
- [NETWORK (ASA, IOS, IOSXR, NXOS)](./docs/network.md#examples)
- [ORACLE](./docs/oracle.md#examples)
- [RACF](./docs/racf.md#examples)
- [STORAGE](./docs/storage.md#examples)
- [TSM](./docs/tsm.md#examples)
- [UNIX (AIX / LINUX / SOLARIS / HP-UX)](./docs/unix.md#examples)
- [VIOS](./docs/vios.md#examples)
- [VMWARE](./docs/vmware.md#examples)
- [WINDOWS (LOCAL / DOMAIN)](./docs/windows.md#examples)

<br>

## Support

Refer to the main [README.md](../../README.md#support) for details on support.

## Deployment

- This is an Ansible Role. It means it is not deployable into Ansible Automation Platform.

Refer to the main [README.md](../../README.md#deployment) for details on how to deploy the project.

<br>

## Known problems and limitations

Refer to the main [README.md](../../README.md#known-problems-and-limitations) for details on problems and limitations.

<br>

## Prerequisites

Refer to the main [README.md](../../README.md#prerequisites) for details on the project prerequisites.

Optional jumphost load balancing is supported via the role ansible-role-jumphost-lb-failover. Enable it by setting jumphost_load_balancing=true; it selects working jumphosts and configures ansible_ssh_common_args for the affected_host.

For prerequisites related to specific systems, refer to:

- [DB2](./docs/db2.md#prerequisites)
- [HACMP](./docs/hacmp.md#prerequisites)
- [MSSQL](./docs/mssql.md#prerequisites)
- [NETWORK (ASA, IOS, IOSXR, NXOS)](./docs/network.md#prerequisites)
- [ORACLE](./docs/oracle.md#prerequisites)
- [RACF](./docs/racf.md#prerequisites)
- [STORAGE](./docs/storage.md#prerequisites)
- [TSM](./docs/tsm.md#prerequisites)
- [UNIX (AIX / LINUX / SOLARIS / HP-UX)](./docs/unix.md#prerequisites)
- [VIOS](./docs/vios.md#prerequisites)
- [VMWARE](./docs/vmware.md#prerequisites)
- [WINDOWS (LOCAL / DOMAIN)](./docs/windows.md#prerequisites)

In case of TSM, VMware and Windows, the playbook supports integration with HashiCorp Vault to retrieve password for subsystems and update credentials for Windows. If the account has HashiCorp Vault integration and wants to use in this project, it must have the credential credtype_hashicorp_vault set in Tower/AAP.

### Cred Type Configuration

- Credential Type Name: | credtype_hashicorp_vault
- Credential Type Description | Credential to be used for HashiCorp Vault

### Input Configuration

````yaml
---
fields:
  - id: vault_url
    type: string
    label: URL for Vault Server
  - id: vault_role_id
    type: string
    label: Vault AppRole ID
  - id: vault_secret_id
    type: string
    label: Vault Secret ID
    secret: true
required:
  - vault_url
  - vault_role_id
  - vault_secret_id
````

### Injector Configuration

````yaml
---
env:
  VAULT_ADDR: '{{ vault_url }}'
  VAULT_AUTH_METHOD: approle
  VAULT_ROLE_ID: '{{ vault_role_id }}'
  VAULT_SECRET_ID: '{{ vault_secret_id }}'
extra_vars:
  ansible_hashi_vault_addr: '{{ vault_url }}'
  ansible_hashi_vault_auth_method: approle
  ansible_hashi_vault_role_id: '{{ vault_role_id }}'
  ansible_hashi_vault_secret_id: '{{ vault_secret_id }}'
````

## License

[Kyndryl Intellectual Property](https://github.com/kyndryl-global-delivery/ce-documentation/blob/master/files/LICENSE.md)
