# `oracle.yml` playbook

## Synopsis

This Ansible playbook is responsible for provisioning actions in user IDs for Oracle instances on Windows and Unix systems.

For more details on Oracle automation please check [UAT Automation-User-Guide](https://kyndryl.sharepoint.com/sites/UAT/SitePages/Ansible-CACF-Automation-User-Guide.aspx)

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
| `instance` | `1.0.0` | `str` | `yes` | The affected instance name where the action will be performed against. |
| `user` | `1.0.0` | `str` | `yes` | The affected username that the action will be performed against. |
| `role` | `1.0.0` | `str` | `yes` | The privilege that will be added to or removed from the user. Variable required for the following actions: **add_privilege**, **remove_privilege**. |
| `password` | `1.0.0` | `str` | `yes` | The password that will be added to the user. Variable required for the following actions: **add_user**, **reset_password**. |
| `encoded_command` | `1.0.0` | `str` | `yes` | Information received from UAT - encrypted Json string, containing provisionig action and correspondig parameters - No default. |
| `provisioning_type` | `1.0.0` | `str` | `yes` | Information received from UAT - The provisioning type that determines the OS that the provisioning action will be executed. |
| `os_family` | `1.0.0` | `str` | `yes` | Information received from UAT - It contains the os_type registered in UAT for the device, for example: linux, unix, windows, ad, hacmp, hacmp_kerberos, kerberos... |
| `instance_name` | `1.0.0` | `str` | `no` | Information received from UAT - Pattern to define the instance name where the provisioning action will be executed against. |

### Variables for Automation Service

| Name | Version added | Type | Required | Description |
| :--- | :---: | :---: | :---: | :--- |
| `affected_host` | `1.0.0` | `str` | `yes` | Information received from AS - Pattern to define the hosts and/or groups in Ansible inventory you want to execute against - No default. |
| `jumphost_load_balancing` | `3.4.0` | `bool` | `no` | Information received from AS - false (default): disables load balancing. true: enables the jumphost load balancing feature, distributing traffic across multiple jumphosts to optimize connection efficiency and availability |

<br>

## Results from execution

| Name | Version added | Type | Returned | Description |
| :--- | :---: | :---: | :---: | :--- |
| `status` | `1.0.0` | `dict` | `always` | Execution status. |

<br>

## Procedure

This Ansible playbook is responsible for provisioning actions in user IDs for Oracle instances on Windows and Unix systems.

Refer to the role [README.md](../README.md) for the supported provisioning actions.

<br>

- Workflow:

```mermaid
flowchart LR
  %% https://en.wikipedia.org/wiki/Flowchart
  %% https://mermaid.js.org/syntax/flowchart.html
  start([start]) --> set_script[Set script to run based on OS type]
  set_script --> set_param[Set script params based on action] --> os_type{ Windows machine? }
  os_type -. No .-> history[Set HISTIGNORE] --> run_script[Run script]
  os_type -. Yes .-> run_script --> set_rc[Set RC variables] --> finish([finish])
```

<br>

## Examples

```yaml
---
- name: Call oracle.yml
  hosts: '{{ affected_host | default("localhost") }},!localhost'
  gather_facts: false
  ignore_unreachable: true
  tasks:
    - name: Include role - Call oracle.yml
      ansible.builtin.include_role:
        name: ansible_role_provisioning
        tasks_from: oracle.yml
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

To have an Oracle database active and use a user in ORA_DBA group or administrator

Refer to the main [README.md](../../../README.md#prerequisites) for details on the project prerequisites.

## License

[Kyndryl Intellectual Property](https://github.com/kyndryl-global-delivery/ce-documentation/blob/master/files/LICENSE.md)
