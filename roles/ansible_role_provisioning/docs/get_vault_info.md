# `get_vault_info.yml` playbook

## Synopsis

This Ansible playbook is responsible for retrieving TSM instance credential data from HashiCorp Vault.

See chapter _[Procedure](#procedure)_ for more details.

<br>

## Variables

| Name | Version added | Type | Required | Description |
| :--- | :---: | :---: | :---: | :--- |
| `country_initial` | `1.0.0` | `str` | `yes` | Variable required to identify the country in HashiCorp Vault path, ex: BR, CO, AR. This variable is used to retrieve the value of TSM instance credentials.|
| `instance_name` | `1.0.0` | `str` | `yes` | Instance name parameter. |

<br>

## Results from execution

| Name | Version added | Type | Returned | Description |
| :--- | :---: | :---: | :---: | :--- |
| `tsm_cred` | `1.0.0` | `str` | `when provisioning type is tsm` | TSM credential value. |
| `tsm_secret` | `1.0.0` | `str` | `when provisioning type is tsm` | TSM secret value. |
| `error` | `1.0.0` | `str` | `failed` | Execution information. |

## Procedure

The Ansible Playbook get_vault_info it will set variables with value taken from the vault.

<br>

- Workflow:

```mermaid
flowchart LR
  %% https://en.wikipedia.org/wiki/Flowchart
  %% https://mermaid.js.org/syntax/flowchart.html
  entrypoint([get_vault_info.yml]) --> get_file{{Get Vault Info ?}}
  get_file -- Succeed --> return([Return code])
  get_file -. Failed .-> return
```

<br>

## Examples

```yaml
---
- name: Get credentials from Vault
  hosts: '{{ affected_host | default("localhost") }},!localhost'
  gather_facts: false
  ignore_unreachable: true
  tasks:
    - name: Include role - Get credentials from Vault
      ansible.builtin.include_role:
        name: ansible_role_provisioning
        tasks_from: get_vault_info.yml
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
