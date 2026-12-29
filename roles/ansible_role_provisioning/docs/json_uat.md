# `json_uat.yml` playbook

## Synopsis

This Ansible playbook is responsible for decoding and decrypting UAT encrypted data.

See chapter _[Procedure](#procedure)_ for more details.

<br>

## Variables

For variables of `provisioning playbook`, refer to [`kyndryl-governance/provisioning.json`](../../../kyndryl-governance/provisioning.json)

<br>

## Results from execution

| Name | Version added | Type | Returned | Description |
| :--- | :---: | :---: | :---: | :--- |
| `json_uat` | `1.0.0` | `dict` | `when json_uat is json` | UAT decrypted data. |

## Procedure

After decrypting the data, a new variable called json_uat will be created and will contain all fields from the encrypted UAT payload.

<br>

- Workflow:

```mermaid
flowchart LR
  %% https://en.wikipedia.org/wiki/Flowchart
  %% https://mermaid.js.org/syntax/flowchart.html
  entrypoint([start]) --> command{{Decrypt the data}}
  command --> succ{Decrypt successful?}
  succ -- No --> return([Return code]) --> finish
  succ -- Yes --> finish([Finish])
```

<br>

## Examples

```yaml
---
- name: Decode command
  hosts: '{{ affected_host | default("localhost") }},!localhost'
  gather_facts: false
  ignore_unreachable: true
  tasks:
    - name: Invoke role - Decode command
      ansible.builtin.include_role:
        name: ansible_role_provisioning
        tasks_from: json_uat.yml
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
