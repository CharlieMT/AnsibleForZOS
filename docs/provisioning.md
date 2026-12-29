# `provisioning.yml` playbook

## Synopsis

This playbook is responsible for invoking the inputs control variables role, validate UAT credentials, invoke connectivity validation role, decrypt the information from UAT payload, call the proper provisioning tasks based on the inputs of UAT and extra variables, post the successful or failure message in Artifacts by calling the return code role.

For more information about the supported systems and details about variables, result from execution, procedure, examples, and pre-requirements of each system check [Provisioning Role](../roles/ansible_role_provisioning/README.md#synopsis).

See chapter _[Procedure](#procedure)_ for more details.

## Variables

For variables of the main playbook, refer to [kyndryl-governance/provisioning.json](../kyndryl-governance/provisioning.json)

For variables related to specific systems, refer to [Provisioning Role](../roles/ansible_role_provisioning/README.md#variables).

## Results from execution

The return code for the executions is designed to identify the system and the action that failed / succeeded. The Job Artifacts contains the following structure in the job_results section

```yaml
job_results:
  hostname:
    prov_<system>_<action>:
      action_rc: 0
      message:  "OK message"
```

**_prov_** - Stands for provisioning.

**_\<system>_** - The affected system that the automation is running against.

**_\<action>_** - The action that was sent by UAT to be executed.

Example for a successful execution that ran against a Linux system to provision a new group:

```yaml
job_results:
  lab_linux:
    prov_linux_create_group:
      action_rc: '0'
      message: ‘The action create_group was executed successful for group test_group.’
```

Example for a failed execution that ran against an Oracle system to add a new user:

```yaml
job_results:
  lab_linux:
    prov_oracle_add_user:
      action_rc: 1-2-1004
      message: ‘Oracle Process NOT found.’
```

- Refer to [README.md](../README.md#results-from-execution) for details on results from execution and return codes.

## Procedure

- Workflow:

```mermaid
flowchart LR
  %% https://en.wikipedia.org/wiki/Flowchart
  %% https://mermaid.js.org/syntax/flowchart.html
  entrypoint([start]) --> initial[Set job properties] -->

  IVC[Invoke input_control_validate role] -.SUCCESS.-> UAT_cred
  IVC -.FAIL.-> set_rc
  UAT_cred[Validate UAT credentials] -.SUCCESS.-> connect
  UAT_cred -.FAIL.-> set_rc
  connect[Invoke connection_validator role] -.SUCCESS.-> decrypt
  connect -.FAIL.-> set_rc
  decrypt[Decrypt UAT payload] -.SUCCESS.-> role
  decrypt -.FAIL.-> set_rc

  role[Run tasks based on extra vars inputs and UAT payload information]  -.SUCCESS.-> rc_succ
  role -.FAIL.-> set_rc

  set_rc[Set failed return code] --> RC
  rc_succ[Set successful return code] --> RC
  RC[Invoke return_code role] --> finish

  finish([finish])
```

## Examples

For example of the main playbook, refer to: [provisioning.yml](../provisioning.yml)

For examples related to specific systems, refer to: [Provisioning Role](../roles/ansible_role_provisioning/README.md#examples).

## Support

Refer to the main [README.md](../README.md#deployment) for details on support.

## Deployment

Refer to the main [README.md](../README.md#deployment) for details on deployment.

## Known problems and limitations

Refer to the main [README.md](../README.md#known-problems-and-limitations) for details on problems and limitations.

## Prerequisites

Refer to the main [README.md](../README.md#prerequisites) for details on prerequisites.

For prerequisites related to specific systems, refer to: [Provisioning Role](../roles/ansible_role_provisioning/README.md#prerequisites).

Optional parameters:

1. set jumphost_load_balancing=true to enable ansible-role-jumphost-lb-failover, which selects working jumphosts and configures ansible_ssh_common_args for the affected_host.

2. uat_customer_name to specify a customer tri-code identifier that replaces gsma_code if gsma_code is not defined. This is used across AWX/AAP organizations, credential names and Vault paths.

## License

[Kyndryl Intellectual Property](https://github.com/kyndryl-global-delivery/ce-documentation/blob/master/files/LICENSE.md)
