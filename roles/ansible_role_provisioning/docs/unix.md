# `unix.yml` playbook

## Synopsis

This Ansible playbook is responsible for provisioning actions in UNIX based systems.

For AIX Kerberos the default value set for the user in registry and SYSTEM is KRB5files (for AIX version 7) or KRB5Afiles (for AIX version < 7)

For more details on UNIX automation please check [UAT Automation-User-Guide](https://kyndryl.sharepoint.com/sites/UAT/SitePages/Ansible-CACF-Automation-User-Guide.aspx)

<br>

## Variables

The variables required by this playbook are previously transformed by the [json_uat.yml](../tasks/json_uat.yml) playbook. The original values must be a json following below example:

```json
{ "action" : "create_user", "user" : "jane_doe", "UID" : "2000" }
```

### Variables for json.UAT

| Name | Version added | Type | Required | Description |
| :--- | :---: | :---: | :---: | :--- |
| `action` | `1.0.0` | `str` | `yes` | The action that will be performed in the user ID. The allowed actions are listed above in _[Synopsis](#Synopsis)_ |
| `user` | `1.0.0` | `str` | `yes` | The affected username that the action will be performed against. |
| `group` | `1.0.0` | `str` | `yes` | The affected group name that the action will be performed against, or that will be used to perform the action in the user. Variable required for the following actions: **add_group**, **create_group**, **create_user**, **delete_group**, **remove_group**. |
| `gecos` | `1.0.0` | `str` | `yes` | The description of the user ID label. Variable required for the following actions: **create_user**, **label_user**. |
| `password` | `1.0.0` | `str` | `yes` | The password that will be added to the user. Variable required for the following actions: *create_user**, **reset_password**, **reset_app_password**. |
| `encoded_command` | `1.0.0` | `str` | `yes` | Information received from UAT - encrypted Json string, containing provisionig action and correspondig parameters - No default. |
| `provisioning_type` | `1.0.0` | `str` | `yes` | Information received from UAT - The provisioning type that determines the OS that the provisioning action will be executed. |
| `os_family` | `1.0.0` | `str` | `yes` | Information received from UAT - It contains the os_type registered in UAT for the device, for example: linux, unix, windows, ad, hacmp, hacmp_kerberos, kerberos... |
| `instance_name` | `1.0.0` | `str` | `no` | Information received from UAT - Pattern to define the instance name where the provisioning action will be executed against. |
| `chgpass` | `3.1.0` | `bool` | `yes` | Variable to Specifies whether a newly created user is required to change their password upon first login |

### Variables for Automation Service

| Name | Version added | Type | Required | Description |
| :--- | :---: | :---: | :---: | :--- |
| `affected_host` | `1.0.0` | `str` | `yes` | Information received from AS - Pattern to define the hosts and/or groups in Ansible inventory you want to execute against - No default. |
| `jumphost_load_balancing` | `3.4.0` | `bool` | `no` | Set manually - false (default): disables load balancing. true: enables the jumphost load balancing feature, distributing traffic across multiple jumphosts to optimize connection efficiency and availability |
| `aix_login` | `4.2.0` | `bool` | `no` | (AIX only, create_user) Optional override for the `/etc/security/user` stanza attribute `login`. If omitted the system default is preserved. Accepts true/false. |
| `aix_rlogin` | `4.2.0` | `bool` | `no` | (AIX only, create_user) Optional override for the `/etc/security/user` stanza attribute `rlogin`. If omitted the system default is preserved. Accepts true/false. |

<br>

## Results from execution

| Name | Version added | Type | Returned | Description |
| :--- | :---: | :---: | :---: | :--- |
| `status` | `1.0.0` | `str` | `always` | Execution status. |

<br>

## Procedure

This Ansible playbook is responsible for provisioning actions in UNIX based systems.

Refer to the role [README.md](../README.md) for the supported provisioning actions.

### AIX login / rlogin management

When creating users on hardened AIX systems the attributes `login` and `rlogin` in `/etc/security/user` may default to `false`, preventing local or remote access. If the encrypted UAT payload includes `aix_login` and/or `aix_rlogin`, the role will enforce those values right after user creation using `chuser` in an idempotent way (it only changes when current value differs). If the fields are absent no modification is performed.

Example snippet inside decrypted payload for a create request:

```json
{
  "action": "create_user",
  "user": "jdoe",
  "group": "staff",
  "gecos": "John Doe",
  "password": "Secret123!",
  "aix_login": true,
  "aix_rlogin": true
}
```

<br>

- Workflow:

```mermaid
flowchart LR
  %% https://en.wikipedia.org/wiki/Flowchart
  %% https://mermaid.js.org/syntax/flowchart.html
  start([start]) --> run[Perform provisioning action based on OS]--> set_rc[Set RC variables] --> finish([finish])
```

<br>

## Examples

```yaml
---
- name: Call unix.yml
  hosts: '{{ affected_host | default("localhost") }},!localhost'
  gather_facts: false
  ignore_unreachable: true
  tasks:
    - name: Include role - Call unix.yml
      ansible.builtin.include_role:
        name: ansible_role_provisioning
        tasks_from: unix.yml
```

<br>

## Support

Refer to the main [README.md](../../../README.md#support) for details on support.

## Deployment

- This is an Ansible Task. It means it is not deployable into Ansible Automation Platform.
- See chapter _[Examples](#examples)_ how to incorporate this Ansible Task into playbooks.

<br>

## Known problems and limitations

Refer to the main [README.md](../../../README.md#known-problems-and-limitations) for details on problems and limitations.

## Prerequisites

Refer to the main [README.md](../../../README.md#prerequisites) for details on the project prerequisites.

## License

[Kyndryl Intellectual Property](https://github.com/kyndryl-global-delivery/ce-documentation/blob/master/files/LICENSE.md)
