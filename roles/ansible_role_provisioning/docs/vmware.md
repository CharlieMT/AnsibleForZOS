# `vmware.yml` playbook

## Synopsis

This Ansible playbook is responsible for provisioning actions in VMWare systems.

For more details on VMware automation please check [UAT Automation-User-Guide](https://kyndryl.sharepoint.com/sites/UAT/SitePages/Ansible-CACF-Automation-User-Guide.aspx)

See chapter _[Procedure](#procedure)_ and _[Prerequisites](#prerequisites)_ for more details.

## Variables

The variables required by this playbook are previously transformed by the [json_uat.yml](../tasks/json_uat.yml) playbook. The original values must be a json following below example:

```json
{ "action" : "create_user", "user" : "jane_doe", "UID" : "2000" }
```

| Name | Version added | Type | Required | Description |
| :--- | :---: | :---: | :---: | :--- |
| `action` | `1.0.0` | `str` | `yes` | The action that will be performed in the user ID. The allowed actions are listed above in _[Synopsis](#Synopsis)_ |
| `user` | `1.0.0` | `str` | `yes` | The affected username that the action will be performed against. |
| `group` | `1.0.0` | `str` | `yes` | The affected group name that the action will be performed against, or that will be used to perform the action in the user. Variable required for the following actions: **add_group**, **create_group**, **delete_group**, **remove_group**. |
| `gecos` | `1.0.0` | `str` | `yes` | The description of the user ID label. Variable required for the following actions: **create_user**, **label_user**. |
| `password` | `1.0.0` | `str` | `yes` | The password that will be added to the user. Variable required for the following actions: *create_user**, **reset_password**, **reset_app_password**. |
| `encoded_command` | `1.0.0` | `str` | `yes` | Information received from UAT - encrypted Json string, containing provisionig action and correspondig parameters - No default. |
| `provisioning_type` | `1.0.0` | `str` | `yes` | Information received from UAT - The provisioning type that determines the OS that the provisioning action will be executed. |
| `os_family` | `1.0.0` | `str` | `yes` | Information received from UAT - It contains the os_type registered in UAT for the device, for example: linux, unix, windows, ad, hacmp, hacmp_kerberos, kerberos... |
| `instance_name` | `1.0.0` | `str` | `no` | Information received from UAT - Pattern to define the instance name where the provisioning action will be executed against. |

### Variables for Automation Service

| Name | Version added | Type | Required | Description |
| :--- | :---: | :---: | :---: | :--- |
| `affected_host` | `1.0.0` | `str` | `yes` | Information received from AS - Pattern to define the hosts and/or groups in Ansible inventory you want to execute against - No default. |
| `jumphost_load_balancing` | `3.4.0` | `bool` | `no` | Set manually - false (default): disables load balancing. true: enables the jumphost load balancing feature, distributing traffic across multiple jumphosts to optimize connection efficiency and availability |

Check the section _[Prerequisites](#Prerequisites)_ for more information about VMWare variables needed.

<br>

## Results from execution

| Name | Version added | Type | Returned | Description |
| :--- | :---: | :---: | :---: | :--- |
| `status` | `1.0.0` | `str` | `always` | Execution status. |

<br>

## Procedure

This Ansible playbook is responsible for provisioning actions in VMWare systems.

Refer to the role [README.md](../README.md) for the supported provisioning actions.

Check the section _[Prerequisites](#Prerequisites)_ for more information about VMWare prerequisites needed.

<br>

- Workflow:

```mermaid
flowchart LR
  %% https://en.wikipedia.org/wiki/Flowchart
  %% https://mermaid.js.org/syntax/flowchart.html
  start([start]) --> pre_tasks[Run pre tasks to add JH to In-Memory Inventory] --> run[Perform provisioning action]--> set_rc[Set RC variables] --> finish([finish])
```

<br>

## Examples

```yaml
---
- name: Call vmware.yml
  hosts: '{{ affected_host | default("localhost") }},!localhost'
  gather_facts: false
  ignore_unreachable: true
  tasks:
    - name: Include role - Call vmware.yml
      ansible.builtin.include_role:
        name: ansible_role_provisioning
        tasks_from: vmware.yml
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

VMware credential must be set in Tower / APP instance following CACF credential standards for VMware, refer to: [credtype_vmware](https://github.com/kyndryl-global-delivery/cacf_docs/blob/gh-pages/credential-guidance/credtype_vmware.md)

The values of `VMWARE_SSOUSER` and `VMWARE_SSOPWD` will be used by the playbook.

If the VMware credential is set in Tower, refer to [`credentials.md`](./credentials.md) to understand how this information is retrieved and how to properly configure the required credentials.

### Credential lookup in Tower

The playbook will search in Tower for a credential that it's in the client org (gsma_code), contains the affected_host name somewhere in the credential name and has the type credtype_vmware. If there is more than one match, the playbook will choose the first one that appears in the search to proceed with the request.

### Credential lookup in HashiCorp Vault

If the VMware credential is set in HashiCorp Vault it must be in the following path:

```yaml
credential:
  'credentials/{{ country_initial | lower }}/{{ gsma_code }}/connection/vmware/standalone/{{ inventory_hostname }}/identity:credential'
secret:
  'credentials/{{ country_initial | lower }}/{{ gsma_code }}/connection/vmware/standalone/{{ inventory_hostname }}/secret:secret'
port:
  'credentials/{{ country_initial | lower }}/{{ gsma_code }}/connection/vmware/standalone/{{ inventory_hostname }}/identity:port'
```

Refer to the main [README.md](../../../README.md#prerequisites) for details on the project prerequisites.

## License

[Kyndryl Intellectual Property](https://github.com/kyndryl-global-delivery/ce-documentation/blob/master/files/LICENSE.md)
