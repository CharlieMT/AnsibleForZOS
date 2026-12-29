# Get credentials tasks

## Synopsis

The tasks in credentials are intended to get the credential information from Tower credentials. These tasks are specific for TSM and VMware systems.

This is required because AS (Automation Services) doesn't have the capability to insert the TSM instance credential and the VMWare credential when the job is launched in Tower based on the information received in the event from UAT. Also, there is no way to add a credential during the job runtime, all credentials needed for the job must be added when the job is launched.

<br>

## Variables

| Name | Version added | Type | Required | Description |
| :--- | :---: | :---: | :---: | :--- |
| `encrypt_credential_name` | `2.0.0` | `str` | `no` | This variable should be used in case the account does not follow the CACF standards for credential creation and should contain the credential name of the credential type credtype_encrypt refer to procedure for further instructions on the credential |
| `tower_credential_name` | `2.0.0` | `str` | `no` | This variable should be used in case the account does not follow the CACF standards for credential creation and should contain the credential name of the credential type Ansible Tower refer to CACF docs for further instructions on the credential |

<br>

## Procedure

The task triggers a new job in Tower with the TSM or VMware credential. It gets the credential information, encrypt it with a public key from the credtype_encrypt (refer to pre req) and 'post' the encrypted information in the job artifacts. The main job waits for the job to finish, gets the encrypted information from the artifacts and decrypt it with a private key and passphrase.

- Workflow:

```mermaid
flowchart LR
  %% https://en.wikipedia.org/wiki/Flowchart
  %% https://mermaid.js.org/syntax/flowchart.html
  start([start]) --> req_cred{ Required credentials set? }
  req_cred -. No .-> abort
  req_cred -. Yes .-> tsm_vm_cred
  tsm_vm_cred{TSM / VMware cred exist in Tower?}
  tsm_vm_cred -. No .-> vault{Client uses Vault?}
  tsm_vm_cred -. Yes .-> get_tower[Get Cred information from Tower] --> launch[Launch a new job in Tower with the credential required by the action] --> encrypt[Encrypt credential information] --> art[Post encrypted information in Artifacts] --> decrypt[Retrieve and decrypt information] --> finish
  vault  -. No .-> abort
  vault  -. Yes .-> get_vault[Get information from Vault] --> finish
  abort[Abort execution] -->
  finish([finish])
```

<br>

## Prerequisites

For the tasks to run properly it needs the following credentials:

- `Ansible Tower` - Refer to [CACF Ansible-Tower-Credtype](https://github.com/kyndryl-global-delivery/cacf_docs/blob/gh-pages/credential-guidance/Ansible-Tower-Credtype.md) for more information.
- `credtype_encrypt` - Below is the information on how to configure this credential.

### How to create a public and private key with passphrase

Run the following commands:

Create a private key with passphrase:

```console
openssl genrsa -aes128 -out private_key.pem 1024
```

Extract the public key and save it:

```console
openssl rsa -in private_key.pem -pubout > public_key.pem
```

The values of private key, public key and passphrase will be used in the credential configuration. Insert the values when creating the credential accordingly.

### Cred Type credtype_encrypt Configuration

- Credential Type Name: | credtype_encrypt
- Credential Type Description | Credential to encrypt and decrypt credential information
- Credential Name: | {{ gsma_code }}_cred_encrypt_decrypt

### Input Configuration

````yaml
---
fields:
  - id: sec_private_key
    type: string
    label: Encrypt Private Key
    format: ssh_private_key
    secret: true
    multiline: true
  - id: sec_passphrase
    type: string
    label: Encrypt / Decrypt Passphrase
    secret: true
  - id: sec_public_key
    type: string
    label: Decrypt Public Key
    secret: true
    multiline: true
required:
  - sec_private_key
  - sec_passphrase
  - sec_public_key
````

### Injector Configuration

````yaml
---
env:
  sec_passphrase: '{{ sec_passphrase }}'
  sec_private_key: '{{ sec_private_key }}'
  sec_public_key: '{{ sec_public_key }}'

````

## License

[Kyndryl Intellectual Property](https://github.com/kyndryl-global-delivery/ce-documentation/blob/master/files/LICENSE.md)
