# `windows.yml` playbook

## Synopsis

This Ansible playbook is responsible for provisioning actions in Windows (AD/local) systems.

For more details on Windows automation please check [UAT Automation-User-Guide](https://kyndryl.sharepoint.com/sites/UAT/SitePages/Ansible-CACF-Automation-User-Guide.aspx)

<br>

## Variables

Except for client_update_vault, os_credential, domain_controller and country_initial, The variables required by this playbook are previously transformed by the [json_uat.yml](../tasks/json_uat.yml) playbook. The original values must be a json following below example:

```json
{ "action" : "create_user", "user" : "jane_doe", "UID" : "2000" }
```

### Variables for json.UAT

| Name | Version added | Type | Required | Description |
| :--- | :---: | :---: | :---: | :--- |
| `action` | `1.0.0` | `str` | `yes` | The action that will be performed in the user ID. The allowed actions are listed above in _[Synopsis](#Synopsis)_ |
| `user` | `1.0.0` | `str` | `yes` | The affected username that the action will be performed against. |
| `group` | `1.0.0` | `str` | `yes` | The affected group name that the action will be performed against, or that will be used to perform the action in the user. Variable required for the following actions: **create_user**, **add_group**, **create_group**, **delete_group**, **remove_group**. |
| `gecos` | `1.0.0` | `str` | `yes` | The description of the user ID label. Variable required for the following actions: **create_user**, **label_user**. |
| `ou` | `1.0.0` | `str` | `yes` | The full Distinguished Name (DN) of the Organizational Unit in Active Directory where the user or group will be managed. (Note: If org_unit_ad is defined, ou will be omitted.|
| `email` | `1.0.0` | `str` | `yes` | The email of the user ID. Variable required for the following actions: **create_user**, **label_user**. |
| `password` | `1.0.0` | `str` | `yes` | The password that will be added to the user. Variable required for the following actions: *create_user**, **reset_password**, **reset_app_password**. |
| `client_update_vault` | `1.0.0` | `str` | `no` | The tri code of the client to update the credentials for the ansible user in HashiCorp Vault and/or Tower/AAP. Default: gsma_code |
| `os_credential` | `1.0.0` | `str` | `no` | The Tower/AAP credential name that will be updated in case the request is for ansible user. |
| `domain_controller` | `1.0.0` | `bool` | `no` | Variable required to identify if the server is a domain controller. This variable is used to update HashiCorp Vault credentials in case of password reset for ansible user.|
| `country_initial` | `1.0.0` | `str` | `no` | Variable required to identify the country in HashiCorp Vault path, ex: BR, CO, AR. This variable is used to update HashiCorp Vault credentials in case of password reset for ansible user.|
| `encoded_command` | `1.0.0` | `str` | `yes` | Information received from UAT - encrypted Json string, containing provisionig action and correspondig parameters - No default. |
| `provisioning_type` | `1.0.0` | `str` | `yes` | Information received from UAT - The provisioning type that determines the OS that the provisioning action will be executed. |
| `os_family` | `1.0.0` | `str` | `yes` | Information received from UAT - It contains the os_type registered in UAT for the device, for example: linux, unix, windows, ad, hacmp, hacmp_kerberos, kerberos... |
| `instance_name` | `1.0.0` | `str` | `no` | Information received from UAT - Pattern to define the instance name where the provisioning action will be executed against. |
| `chgpass` | `3.1.0` | `bool` | `yes` | Variable to Specifies whether a newly created user is required to change their password upon first login |
| `label` | `3.3.0` | `str` | `no` | Specify the Windows user attribute to which the gecos value should be assigned. Supported values: `pager`, `mail`, `telephoneNumber`, `mobile`, `department`, `title`, `streetAddress`, `st`, `postalCode`, `company`, `physicalDeliveryOfficeName`, `postOfficeBox`, `homePhone`, `ipPhone`, `description`, `extensionAttribute15`, `info`. ( This takes precedence over `json_uat.label`) |

### Variables for Automation Service

| Name | Version added | Type | Required | Description |
| :--- | :---: | :---: | :---: | :--- |
| `affected_host` | `1.0.0` | `str` | `yes` | Information received from AS - Pattern to define the hosts and/or groups in Ansible inventory you want to execute against - No default. |
| `org_unit_ad` | `3.2.0` | `str` | `yes` | The full Distinguished Name (DN) of the Organizational Unit in Active Directory where the user or group will be managed. |
| `label_ad` | `3.3.0` | `str` | `no` | Specify the Windows user attribute to which the gecos value should be assigned. Supported values: `pager`, `mail`, `telephoneNumber`, `mobile`, `department`, `title`, `streetAddress`, `st`, `postalCode`, `company`, `physicalDeliveryOfficeName`, `postOfficeBox`, `homePhone`, `ipPhone`, `description`,`extensionAttribute15`, `info`. |
| `jumphost_load_balancing` | `3.4.0` | `bool` | `no` | It enables the jumphost load balancing feature, distributing traffic across multiple jumphosts to optimize connection efficiency and availability |

<br>

## Results from execution

| Name | Version added | Type | Returned | Description |
| :--- | :---: | :---: | :---: | :--- |
| `status` | `1.0.0` | `str` | `always` | Execution status. |

<br>

## Procedure

This Ansible playbook is responsible for provisioning actions in Windows (AD/local) systems.

Refer to the role [README.md](../README.md) for the supported provisioning actions.

When the request for password reset is for the automation user, it will try to update the user password in HashiCorp Vault and Tower/AAP after resetting the password.

- See chapter _[Prerequisites](#prerequisites)_ for more details about HashiCorp credential details.

- Workflow:

```mermaid
flowchart LR
  %% https://en.wikipedia.org/wiki/Flowchart
  %% https://mermaid.js.org/syntax/flowchart.html
  start([start]) --> domain{AD server?}
  domain -. No .-> run_local[Perform provisioning action locally] --> set_rc
  domain -. Yes .-> run[Perform provisioning action in AD] --> set_rc[Set RC variables] --> finish([finish])
```

<br>

## Examples

```yaml
---
- name: Call windows.yml
  hosts: '{{ affected_host | default("localhost") }},!localhost'
  gather_facts: false
  ignore_unreachable: true
  tasks:
    - name: Include role - Call windows.yml
      ansible.builtin.include_role:
        name: ansible_role_provisioning
        tasks_from: windows.yml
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

If the account needs to update credentials in HashiCorp Vault for the automation user, refer to the main role [README.md](../README.md)

Refer to the main [README.md](../../../README.md#prerequisites) for details on the project prerequisites.

## License

[Kyndryl Intellectual Property](https://github.com/kyndryl-global-delivery/ce-documentation/blob/master/files/LICENSE.md)
