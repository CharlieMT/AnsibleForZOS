# `racf.yml` playbook

## Synopsis

This Ansible playbook is responsible for provisioning actions in RACF systems.

For more details on RACF automation please check [UAT Automation-User-Guide](https://kyndryl.sharepoint.com/sites/UAT/SitePages/Ansible-CACF-Automation-User-Guide.aspx)

<br>

## Variables

All variables required by this playbook are previously transformed by the [json_uat.yml](../tasks/json_uat.yml) role, except for one, `parmlib`, that must be provided via inventory or extra variables. For more details on how to set the variables values, please check [Provisioning variables](../../ansible_role_provisioning/README.md#variables). The variables provided via [json_uat.yml](../tasks/json_uat.yml) role must be a json following below example:

```json
{ "action" : "create_user", "user" : "jane_doe", "UID" : "2000" }
```

### Variables for json.UAT

| Name | Version added | Type | Required | Description |
| :--- | :---: | :---: | :---: | :--- |
| `parmlib` | `1.0.0` | `str` | `yes` | Name of a file with the parameters for creating users. The complete filename needs to be <`parmlib`>. PARMLIB and the file must be set according to the [RACF Host Setup](../../ansible_role_provisioning/docs/racf_host_setup.md) document. The default value is the automation user username.  Variable required for the following action: **create_user** |
| `action` | `1.0.0` | `str` | `yes` | The action that will be performed in the user ID. The allowed actions are listed above in _[Synopsis](#Synopsis)_ |
| `user` | `1.0.0` | `str` | `yes` | The affected username that the action will be performed against. |
| `group` | `1.0.0` | `str` | `yes` | The group name that will be used to perform the action in the user. Variable required for the following actions: **add_group**, **create_user**, **remove_group**. |
| `gecos` | `1.0.0` | `str` | `yes` | The description of the user ID label. Variable required for the following actions: **create_user**, **label_user**. |
| `email` | `1.0.0` | `str` | `yes` | The email of the user ID. Variable required for the following actions: **create_user**. |
| `fullnm` | `1.0.0` | `str` | `yes` | The full name of the user ID. Variable required for the following actions: **create_user**. |
| `password` | `1.0.0` | `str` | `yes` | The password that will be added to the user. Variable required for the following actions: **create_user**, **reset_password**. |
| `service_name` | `1.0.0` | `str` | `no` | Information received from UAT - Required for RACF create and remove users actions. It contains the type of the request, it can be either be Personal or Application. |
| `encoded_command` | `1.0.0` | `str` | `yes` | Information received from UAT - encrypted Json string, containing provisionig action and correspondig parameters - No default. |
| `provisioning_type` | `1.0.0` | `str` | `yes` | Information received from UAT - The provisioning type that determines the OS that the provisioning action will be executed. |
| `os_family` | `1.0.0` | `str` | `yes` | Information received from UAT - It contains the os_type registered in UAT for the device, for example: linux, unix, windows, ad, hacmp, hacmp_kerberos, kerberos... |
| `instance_name` | `1.0.0` | `str` | `no` | Information received from UAT - Pattern to define the instance name where the provisioning action will be executed against. |

### Variables for Automation Service

| Name | Version added | Type | Required | Description |
| :--- | :---: | :---: | :---: | :--- |
| `affected_host` | `1.0.0` | `str` | `yes` | Information received from AS - Pattern to define the hosts and/or groups in Ansible inventory you want to execute against - No default. |
| `parmlib` | `1.0.0` | `str` | `no` | Set manually - Required for RACF create and remove users actions. Prefix of the DATASET where the configurations required for the playbook execution are located. |
| `jumphost_load_balancing` | `1.0.0` | `bool` | `no` | Set manually - false (default): disables load balancing. true: enables the jumphost load balancing feature, distributing traffic across multiple jumphosts to optimize connection efficiency and availability |

<br>

## Results from execution

| Name | Version added | Type | Returned | Description |
| :--- | :---: | :---: | :---: | :--- |
| `status` | `1.0.0` | `str` | `always` | Execution status. |

<br>

## Procedure

This Ansible playbook is responsible for provisioning actions in RACF systems.

Refer to the role [README.md](../README.md) for the supported provisioning actions.

<br>

- Workflow:

```mermaid
flowchart LR
  %% https://en.wikipedia.org/wiki/Flowchart
  %% https://mermaid.js.org/syntax/flowchart.html
  start([start]) --> run[Perform provisioning action]--> set_rc[Set RC variables] --> finish([finish])
```

<br>

## Examples

```yaml
---
- name: Call racf.yml
  hosts: '{{ affected_host | default("localhost") }},!localhost'
  gather_facts: false
  ignore_unreachable: true
  tasks:
    - name: Include role - Call racf.yml
      ansible.builtin.include_role:
        name: ansible_role_provisioning
        tasks_from: racf.yml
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

The RACF host must be set up according to the [RACF Host Setup](../../ansible_role_provisioning/docs/racf_host_setup.md) document.

Refer to the main [README.md](../../../README.md#prerequisites) for further details on the project prerequisites.

## License

[Kyndryl Intellectual Property](https://github.com/kyndryl-global-delivery/ce-documentation/blob/master/files/LICENSE.md)
