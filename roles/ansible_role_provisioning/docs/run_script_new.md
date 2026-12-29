# `run_script_new.yml` playbook

## Synopsis

This Ansible playbook is responsible for running scripts in Unix and Windows endpoints.

See chapter _[Procedure](#procedure)_ for more details.

<br>

## Variables

| Name | Version added | Type | Required | Description |
| :--- | :---: | :---: | :---: | :--- |
| `run_script` | `1.0.0` | `str` | `yes` | The script name. |
| `script_parameters` | `1.0.0` | `str` | `yes` | The parameters that will be used in the script. |

<br>

## Results from execution

| Name | Version added | Type | Returned | Description |
| :--- | :---: | :---: | :---: | :--- |
| `output_script_unix` | `1.0.0` | `str` | `when os type is not windows` | Result of the extractor script on the endpoint Unix server. |
| `output_script_windows` | `1.0.0` | `str` | `when os type is windows and extractor extension is not .ps1` | Result of the executable extractor script on the endpoint Windows server. |

## Procedure

The Ansible Playbook run_script_new it will run the script on endpoint and set the result.

<br>

- Workflow:

```mermaid
flowchart LR
  %% https://en.wikipedia.org/wiki/Flowchart
  %% https://mermaid.js.org/syntax/flowchart.html
  entrypoint([run_script_new.yml]) --> run_script_new{{Run Script New ?}}
  run_script_new -- Succeed --> return([Return code])
  run_script_new -. Failed .-> return
```

<br>

## Examples

```yaml
---
- name: Run script
  hosts: '{{ affected_host | default("localhost") }},!localhost'
  gather_facts: false
  ignore_unreachable: true
  tasks:
    - name: Inlcude role - Run script
      ansible.builtin.include_role:
        name: ansible_role_provisioning
        tasks_from: run_script_new.yml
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
