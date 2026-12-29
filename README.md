# Ansible Project UAT

## Synopsis

This project contains the playbook and role related to UAT provisioning actions performed on endpoints.

The result of the execution is not sent to UAT by this project playbook. To understand how the integration between UAT and this project works, refer to: [`UAT Automation User Guide`](https://kyndryl.sharepoint.com/sites/UAT/SitePages/Ansible-CACF-Automation-User-Guide.aspx)

Refer to [`provisioning playbook`](docs/provisioning.md) docs for details on the main playbook. For information about the supported systems and details about variables, result from execution, procedure, examples, and pre-requirements of each system, refer to [`provisioning role`](./roles/ansible_role_provisioning/README.md#synopsis) docs.

Check information and standards through [`Integration with Ansible CACF (via I-AIOPs)`](https://kyndryl.sharepoint.com/sites/UAT/SitePages/Integration-with-I-AIOPs-1.aspx)

### Technical / Business Analysis

**What is the value to the client?** The playbook and role within this project bring value to Kyndryl teams and the clients by eliminating the need of the IAM/SA team logging in to the server to perform the provisioning tasks, resulting in cost saving and toil reduction.

**What kind of resource utilization does this playbook have?** The endpoint resources utilized by the playbooks are Memory and CPU, it should not be a high utilization as it does not perform complex and long-running tasks, the changes performed on the server are related to group / user ID management.

**How complex is to implement this playbook?** The complexity to implement this playbook is handled by UAT tool, as the playbooks will only execute the tasks informed in the variables and parameters which are sent by UAT.

**Does this playbook make any changes to the server?** The changes make in the server are related to group / user ID management.

**How often should I run this automation?** The frequency of executions is based on when UAT needs to perform the provision actions in User IDs and groups. The execution is triggered by event (UAT request) and should not be used as a schedule playbook or manual executions.

## Variables

For variables of `provisioning playbook`, refer to [`kyndryl-governance/provisioning.json`](kyndryl-governance/provisioning.json)

and / or

For variables of `provisioning role`, refer to [`ansible_role_provisioning`](./roles/ansible_role_provisioning/README.md#variables)

## Results from execution

| status | rc_number | rc_group | rc_support | rc_message |
| :--- | :---: | :---: | :---: | :--- |
| `OK` | `-` | `-` | `-` |  |
| `NOK - Failed Run Script` | `800` | `framework_playbook` | `developer` | Unknown error during execution of script on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - Failed Json UAT` | `801` | `framework_playbook` | `developer` | Unknown error during execution of tasks to decrypt the UAT payload in JSON format, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - Failed Vault` | `802` | `framework_playbook` | `developer` | Unknown error during execution of tasks to lookup Vault information for TSM, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - Failed get credentials info from Tower` | `806` | `framework_playbook` | `developer` | Unknown error during execution of tasks to get credentials info from Tower, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - Failed to validate credential in Tower` | `807` | `framework_playbook` | `developer` | Unknown error during execution of tasks to validate if subsystem credential(TSM or VMware) exist in Tower, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - Failed to encrypt credential` | `808` | `framework_playbook` | `developer` | Unknown error during execution of tasks to encrypt credential, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - Failed to decrypt credential` | `809` | `framework_playbook` | `developer` | Unknown error during execution of tasks to decrypt credential with data received from Tower artifacts, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - Untracked error message` | `999` | `framework_playbook` | `developer` | Untracked error message, open an issue to development team. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - add_group` | `1001` | `framework_playbook` | `developer` | General error while trying to execute _**add_group**_ action on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - add_privilege` | `1002` | `framework_playbook` | `developer` | General error while trying to execute _**add_privilege**_ action on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - add_role` | `1003` | `framework_playbook` | `developer` | General error while trying to execute _**add_role**_ action on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - add_user` | `1004` | `framework_playbook` | `developer` | General error while trying to execute _**add_user**_ action on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - create_group` | `1005` | `framework_playbook` | `developer` | General error while trying to execute _**create_group**_ action on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - create_user` | `1006` | `framework_playbook` | `developer` | General error while trying to execute _**create_user**_ action on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - delete_group` | `1007` | `framework_playbook` | `developer` | General error while trying to execute _**delete_group**_ action on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - disable_user` | `1008` | `framework_playbook` | `developer` | General error while trying to execute _**disable_user**_ action on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - enable_user` | `1009` | `framework_playbook` | `developer` | General error while trying to execute _**enable_user**_ action on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - label_user` | `1010` | `framework_playbook` | `developer` | General error while trying to execute _**label_user**_ action on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - remove_group` | `1011` | `framework_playbook` | `developer` | General error while trying to execute _**remove_group**_ action on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - remove_user` | `1012` | `framework_playbook` | `developer` | General error while trying to execute _**remove_user**_ action on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - reset_app_password` | `1013` | `framework_playbook` | `developer` | General error while trying to execute _**reset_app_password**_ action on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - reset_password` | `1014` | `framework_playbook` | `developer` | General error while trying to execute _**reset_password**_ action on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - unlock_user` | `1015` | `framework_playbook` | `developer` | General error while trying to execute _**unlock_user**_ action on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - pre_tasks` | `1016` | `framework_playbook` | `developer` | General error while trying to execute _**pre_tasks**_ on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - remove_privilege` | `1017` | `framework_playbook` | `developer` | General error while trying to execute _**remove_privilege**_ action on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - remove_role` | `1018` | `framework_playbook` | `developer` | General error while trying to execute _**remove_role**_ action on host, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - Python requirements` | `2999` | `prerequisite` | `account` | Python version in the endpoint is not supported or is misconfigured, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - Password Reuse` | `3000` | `framework_playbook` | `account` | Recently used password is not valid for reuse, refer to the Job Artifacts for more details on the error message. This issue must be handled by the team that handles the password patterns in UAT. |
| `NOK - Password Complexity` | `3001` | `framework_playbook` | `account` | Password informed is out of system password complexity compliance, refer to the Job Artifacts for more details on the error message. This issue must be handled by the team that handles the password patterns in UAT. |
| `NOK - Password Length` | `3002` | `framework_playbook` | `account` | Password informed is out of system password length compliance, refer to the Job Artifacts for more details on the error message. This issue must be handled by the team that handles the password patterns in UAT. |
| `NOK - HashiCorp Vault` | `3003` | `service_issue` | `account` | An error occurred while trying to communicate with HashiCorp Vault, refer to the Job Artifacts for more details on the error message. This issue must be handled by the team that supports HashiCorp Vault infrastructure. |
| `NOK - Oracle Process` | `3004` | `framework_playbook` | `account` | Oracle process was not found, refer to the Job Artifacts for more details on the error message. Oracle process must be running for provisioning actions to work, this issue must be handled by the account SME. |
| `NOK - UAT requirements` | `3005` | `prerequisite` | `account` | UAT credential type is missing, or it is not configured correctly. See chapter _[Procedure](#procedure)_ for more details on the credential configuration. This issue must be handled by the team that configured the automation in Automation Services along with TAA. |
| `NOK - TSM ANR Message` | `3007` | `framework_playbook` | `account` | TSM ANR error message raised during execution, refer to the Job Artifacts for more details on the error message. There is a huge list of TSM ANR error messages, the ANR error must be analyzed and handled by the account SME. |
| `NOK - TSM schedule table` | `3008` | `framework_playbook` | `account` | Action could not be performed because the user has records in the TSM schedule table. This issue must be handled by the account SME. |
| `NOK - AIX error 3004-622` | `3009` | `framework_playbook` | `account` | The error: *3004-622 An error occurred updating the password database* was raised while performing the action, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - SQLPLUS ERROR` | `3010` | `framework_playbook` | `account` | An SQLPLUS ERROR on the server side occurred while performing the action, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - Empty UAT command` | `3011` | `misconfiguration` | `account` | Misconfiguration in UAT. The command was empty or was not encrypted correctly. This might be because the platform in UAT is not sending the information in JSON format. This issue must be handled by the team that manages the device in UAT along with UAT team. |
| `NOK - ORACLE_HOME` | `3012` | `framework_playbook` | `account` | Not able to set ORACLE_HOME on the server, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - Failed to connect` | `3013` | `connection_issue` | `account` | A connection issue happened during the job execution, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account technical team responsible for connectivity. |
| `NOK - Not exist in /etc/passwd` | `3014` | `framework_playbook` | `account` | Action was not completed because the user does not exist in /etc/passwd, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - Not owned by` | `3015` | `framework_playbook` | `account` | Action was not completed because the file is now owned by the user, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - Does not exist` | `3016` | `framework_playbook` | `account` | Action was not completed because the user does not exist, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - 3004-692 Error changing` | `3017` | `framework_playbook` | `account` | The server raised the error 3004-692 Error changing while performing the action, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - Dependent module` | `3018` | `framework_playbook` | `account` | There is a dependent Python module that was not found or is broken, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - no such user` | `3019` | `framework_playbook` | `account` | Action was not completed because the user does not exist, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - username is invalid` | `3020` | `framework_playbook` | `account` | Action was not completed because the username is invalid, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - has no attribute 'action'` | `3021` | `misconfiguration` | `account` | Misconfiguration in UAT. The command was empty or was not encrypted correctly. This might be because the platform in UAT is not sending the information in JSON format. This issue must be handled by the team that manages the device in UAT along with UAT team. |
| `NOK - Only the system administrator can change` | `3022` | `framework_playbook` | `account` | Action was not completed because only the system administrator can change the password, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - Win32ErrorCode 1385` | `3023` | `framework_playbook` | `account` | Server raised the error Win32ErrorCode 1385 and the action could not be completed, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - Win32ErrorCode 1909` | `3024` | `framework_playbook` | `account` | Server raised the error Win32ErrorCode 1909 and the action could not be completed, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - Win32ErrorCode 1787` | `3025` | `framework_playbook` | `account` | Server raised the error Win32ErrorCode 1787 and the action could not be completed, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - Authentication token is no longer valid` | `3026` | `framework_playbook` | `account` | Authentication token is no longer valid and the action could not be completed, refer to the Job Artifacts for more details on the error message.  This issue must be handled by the account SME. |
| `NOK - Insufficient number of digits` | `3027` | `framework_playbook` | `account` | Password informed is out of system password complexity compliance, refer to the Job Artifacts for more details on the error message. This issue must be handled by the team that handles the password patterns in UAT. |
| `NOK - Cannot manage the target account` | `3028` | `framework_playbook` | `account` | Cannot manage the target account due to conflicting AD permissions, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - Shared connection to` | `3029` | `connection_issue` | `account` | A connection issue happened during the job execution, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account technical team responsible for connectivity. |
| `NOK - Unable to log on` | `3030` | `connection_issue` | `account` | A connection issue happened during the job execution, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account technical team responsible for connectivity. |
| `NOK - Vault secret doesn't seem to exist` | `3031` | `connection_issue` | `account` | Not able to retrieve credentials from Vault... the path doesn't seem to exist, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account technical team responsible for connectivity. |
| `NOK - Errno 110` | `3032` | `connection_issue` | `account` | Unknown error while connecting to vCenter or ESXi API, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account technical team responsible for connectivity. |
| `NOK - Must login as root` | `3033` | `framework_playbook` | `account` | To change the password for root account it must be executed as root, however in storage devices sudo and su are not found, so it is not able to escalate to root to execute the commands. This issue must be handled by the account SME. |
| `NOK - Win32ErrorCode 5` | `3034` | `misconfiguration` | `account` | Ansible user is not allowed to execute the action due to access denied, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - External policy` | `3035` | `framework_playbook` | `account` |  The account is controlled by external policy, not able to perform the action, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - SSH connection failed` | `3036` | `connection_issue` | `account` | A connection issue happened during the job execution, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account technical team responsible for connectivity. |
| `NOK - Syntax error` | `3037` | `framework_playbook` | `account` | An unexpected character was added in the password, this issue usually happens in TSM, refer to the Job Artifacts for more details on the error message. This issue must be handled by the team that handles the password patterns in UAT. |
| `NOK - TSM ANS Message` | `3038` | `framework_playbook` | `account` | TSM ANS error message raised during execution, refer to the Job Artifacts for more details on the error message. There is a huge list of TSM ANS error messages, the ANR error must be analyzed and handled by the account SME. |
| `NOK - Connection aborted` | `3039` | `connection_issue` | `account` | A connection issue happened during the job execution, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account technical team responsible for connectivity. |
| `NOK - Access is denied` | `3040` | `prerequisite` | `account` | Ansible user is not allowed to execute the action due to access denied, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - Username Length` | `3041` | `framework_playbook` | `account` | Username informed is out of system username length compliance, refer to the Job Artifacts for more details on the error message. This issue must be handled by the team that handles the username patterns in UAT. |
| `NOK - Database Name not set` | `3042` | `framework_playbook` | `account` | Database Name not set, hence not able to perform the action, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - credential type credtype_encrypt` | `3043` | `framework_playbook` | `account` | The credential type credtype_encrypt was not found in the execution. Add the credential type credtype_encrypt to fix the problem. This issue must be handled by the team that configured the automation in Automation Services along with TAA. |
| `NOK - credential type Ansible Tower` | `3044` | `framework_playbook` | `account` | The credential type Ansible Tower was not found in the execution. Add the credential type Ansible Tower to fix the problem. This issue must be handled by the team that configured the automation in Automation Services along with TAA. |
| `NOK - Vault and Credentials` | `3045` | `framework_playbook` | `account` | The credential types credtype_encrypt and Vault credentials were not found in the execution. Add the credentials to fix the problem. This issue must be handled by the team that configured the automation in Automation Services along with TAA.|
| `NOK - Unable to encrypt credential info` | `3046` | `framework_playbook` | `developer` | Failed to encrypt the information collected from the credentials, refer to the Job Artifacts for more details on the error message. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - Insufficient access rights` | `3047` | `prerequisite` | `account` | Ansible user is not allowed to execute the action due to insufficient access rights, refer to the Job Artifacts for more details on the error message. This issue must be handled by the account SME. |
| `NOK - Decrypt failed` | `3048` | `framework_playbook` | `account` | Unable to decrypt information on encoded_command variable, refer to the Job Artifacts for more details on the error message. This issue happens when the data informed is not a valid encrypted base64 string or when the public key used to encrypt the information in UAT does not match the playbook private key, both keys must be a pair of each other for the decrypt to work. See chapter _[Procedure](#procedure)_ for more details on the credential. This issue must be handled by UAT and Tower Admin team. |
| `NOK - Decrypt not a valid JSON` | `3049` | `misconfiguration` | `account` | Misconfiguration in UAT. The command was empty or was not encrypted correctly. This might be because the platform in UAT is not sending the information in JSON format. This issue must be handled by the team that manages the device in UAT along with UAT team. |
| `NOK - Update Vault/Tower` | `3050` | `framework_playbook` | `developer` | Failed to update automation user password in HashiCorp Vault or Tower/AAP. Open an issue to the development team. See chapter _[Support](#Support)_ for more details. |
| `NOK - Additional credential` | `3051` | `prerequisite` | `account` | No credentials found in Tower to process the subsystem (VMware or TSM) request, also HashiCorp credential was not in the job template. The credential must be added in AAP/Tower following each provisioning type: [TSM](roles/ansible_role_provisioning/docs/tsm.md#prerequisites) / [VMware](roles/ansible_role_provisioning/docs/vmware.md#prerequisites). This issue must be handled by Tower Admin team. |
| `NOK - dsmadmc` | `3052` | `prerequisite` | `account` | No dsmadmc client found on endpoint, dsmadmc is needed to run provisioning tasks in TSM. This issue must be handled by the account SME.  |
| `NOK - Ansible module` | `3053` | `framework_playbook` | `developer` | Unknown error during execution of an Ansible module. Open an issue to the development team. See chapter _[Support](#Support)_ for more details.  |
| `NOK - user expiration date` | `3054` | `framework_playbook` | `account` | Unable to retrieve the user password expiration date. This might be due to the user entry in the shadow file, please check the shadow file and make sure that it is correctly set. This issue must be handled by the account SME. |
| `NOK - invalid password` | `3055` | `framework_playbook` | `account` | The password informed in the request is invalid as per the system requirements. This issue must be handled by the team that handles the password patterns in UAT. |
| `NOK - Machine not domain-joined` | `3056` | `prerequisite` | `account` | The provisioning task failed because the 'os_family' parameter was set to 'ad' but the target machine is not joined to a domain. Domain operations require a properly domain-joined machine. This issue must be handled by the account SME to either join the machine to the appropriate domain or update the request to use 'local' instead of 'ad' for os_family. |
| `NOK - Connection` | | `connection_issue` | `account` | Any other return code related to connection_issue it is documented in [ansible_role_connection_validator](https://github.com/kyndryl-global-delivery/ansible_role_connection_validator#results-from-execution). This issue must be handled by the account technical team responsible for connectivity. |

## Examples

For examples related to `provisioning`, refer to [`provisioning.yml`](provisioning.yml)

## Procedure

[Provisioning playbook](docs/provisioning.md) is the main playbook of this project and [provisioning role](./roles/ansible_role_provisioning/README.md#synopsis) is the main role, check each doc for details.

The actions performed on the server are based on the UAT request type. Refer to [provisioning role](./roles/ansible_role_provisioning/README.md#synopsis) to check all available actions for each of the systems supported.

The tasks executed on the server are the connection validation tasks and the provisioning tasks itself (reset password, create user, remove user, etc.), tasks such encrypt and decrypt runs locally in Tower host.

## Support

### New Requests and Enhancements

Submit through our [AHA portal](https://kyndryl.ideas.aha.io)

### Support & Incidents

To open a bug report, enhancement or support request via servicenow

- Login to the [Platform support](https://kyndryleu.service-now.com/pl_tools) portal using Kyndryl ID Note: If User doesn't have access to raise incident.Request for access and it will be enabled in 24 hrs.
- Click Create incident
- Fill Short Description and Description of Issue by providing detailed step to recreate the issue
- Select 'Global Automation (GA)' in Capability/ Tools
- Select 'Global automation - GLOBAL' in 'Location of Capability/Tool Instance'
- Select Issue category as 'General'
- Select priority as per the below mentioned table.
- Submit the request.

## Deployment

For deployment, the account must be onboarded on AIOps and UAT. Refer to [UAT Sharepoint](https://kyndryl.sharepoint.com/sites/UAT) and [Integrated AIOps Sharepoint](https://kyndryl.sharepoint.com/sites/IntegratedAIOps) for onboard information.

The deployment of the playbook will be done via [AIOps](https://delivery.kyndryl.net/home/) using [Extension Services](https://kyndryl.sharepoint.com/sites/IAIOpsDocs/SitePages/Onboarding-accounts.aspx) (to configure and deploy UAT extension) and [Automation Services](https://kyndryl.sharepoint.com/sites/CTO-Automation/SitePages/Enablement-Pre.aspx) (to configure and deploy the automation). Check [`Integration with Ansible CACF (via I-AIOPs)`](https://kyndryl.sharepoint.com/sites/UAT/SitePages/Integration-with-I-AIOPs-1.aspx) for assistance on how to deploy it.

## Known problems and limitations

This is not a standard project, even though it's possible to execute the playbook manually, it's not recommended. The playbook should be triggered based on an UAT request that flows through Extension Services, Automation Services and then executes the playbook in Tower.

- `STORAGE`: Depending on the device setup, the automation is not able to reset the password of **root** account. To perform this action the user must be root, and we can't elevate the privileges to root as sudo and su are not installed in Storage devices.
- `TSM`: There are some characters like **)** and **&** that are not accepted by TSM password and if the password from UAT comes with these characters, it will break the command line and raise an error.
- `UNIX`: There is a known issue that causes the Ansible user module to fail when it's not possible to retrieve the password expiration date from the shadow file, this issue is fixed in [Ansible 2.16](https://github.com/ansible/ansible/blob/stable-2.16/changelogs/CHANGELOG-v2.16.rst).

## Prerequisites

Execution environment with Ansible 2.15 or higher needs to be used for this solution.

Communication between UAT and Extension Services.

Accounts must be onboarded in AIOps and UAT. For more details on UAT Prerequisites, refer to: [UAT Automation User Guide](https://kyndryl.sharepoint.com/sites/UAT/SitePages/Ansible-CACF-Automation-User-Guide.aspx)

### All systems prerequisites

- **Credential** [**credtype_uatools**](https://github.com/kyndryl-global-delivery/cacf_docs/blob/gh-pages/credential-guidance/credtype_uatools.md) - The UAT credential must be available and correctly configured in the Tower/AAP instance. The information within the credential must be provided by UAT team and set in Tower by the Tower admin. This credential contains the *public key*, *private* key and *passphrase* needed to decrypt the encrypted information received from UAT request. The information on this credential is valid for the UAT Instance, so it's not needed to create multiple credentials for each account, except if there are accounts receiving requests from multiple UAT instances in the Ansible Tower / AAP or if the credential values change from account to account.

### RACF

- **Host Setup** - RACF systems requires additional configurations. Refer to [RACF Host Setup](roles/ansible_role_provisioning/docs/racf_host_setup.md) for more information.

### TSM

- **Credential** [credtype_tsm_server_v3](https://github.com/kyndryl-global-delivery/cacf_docs/blob/gh-pages/credential-guidance/credtype_tsm_server_v3.md) - For TSM the credential that contains the TSM information such as username and password, must be set in the credtype_tsm_server_v3. Refer to [TSM docs](roles/ansible_role_provisioning/docs/tsm.md) for more information.

- **Credential** [credtype_encrypt](roles/ansible_role_provisioning/docs/credentials.md#cred-type-credtype_encrypt-configuration) - For the process to retrieve the credentials from Tower, the cred type credtype_encrypt must be configured. Refer to [Credential docs](roles/ansible_role_provisioning/docs/credentials.md) and [TSM docs](roles/ansible_role_provisioning/docs/tsm.md#prerequisites) for more information.

### VMware

- **Credential** [credtype_vmware](https://github.com/kyndryl-global-delivery/cacf_docs/blob/gh-pages/credential-guidance/credtype_vmware.md) - For VMware provisioning actions to work properly the credential that contains the VMware information such as username and password, must be set in Tower. Refer to [VMware docs](roles/ansible_role_provisioning/docs/vmware.md) for more information.

- **Credential** [credtype_encrypt](roles/ansible_role_provisioning/docs/credentials.md#cred-type-credtype_encrypt-configuration) - For the process to retrieve the credentials from Tower, the cred type credtype_encrypt must be configured. Refer to [Credential docs](roles/ansible_role_provisioning/docs/credentials.md) and [VMware docs](roles/ansible_role_provisioning/docs/vmware.md#prerequisites) for more information.

## License

[Kyndryl Intellectual Property](https://github.com/kyndryl-global-delivery/ce-documentation/blob/master/files/LICENSE.md)
