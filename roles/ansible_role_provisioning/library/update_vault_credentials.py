#!/usr/bin/python
# -*- coding: utf-8 -*-

# @author Izabelle.Nascimento <Izabelle.Nascimento@kyndryl.com>
# @author Ricardo Adratt <ricardo.adratt@kyndryl.com>
# @author Rodrigo dos santos Chaves <rschaves@kyndryl.com>
# @copyright (c) Kyndryl Inc. 2021. All Rights Reserved.
# @license Kyndryl Intellectual Property

''' Update credentials to vault '''

import os
from json import dumps, loads
from requests import post
from ansible.module_utils.basic import AnsibleModule


# https://docs.ansible.com/ansible/devel/dev_guide/developing_modules_documenting.html#documentation-block
DOCUMENTATION = r'''
---
module: update_vault_credentials
short_description: Update credentials to Vault
version: 1.0.0
description:
    - "Will connect to Vault to update secrets"
    - "Client must sent the client GSMA present on inventory"
author:
    - Izabelle.Nascimento <Izabelle.Nascimento@kyndryl.com>
    - Ricardo Adratt <ricardo.adratt@kyndryl.com>
    - Rodrigo dos santos Chaves <rschaves@kyndryl.com>
options:
  secret:
    domain:
      description:
        - User domain
      type: string
      version_added: 1.0.0
    is_domain:
      description:
        - Identify if user is a domain
      type: string
      version_added: 1.0.0
    is_controller:
      description:
        - Identify if host is a domain controller
      type: string
      version_added: 1.0.0
    required: true
    type: dict
    version_added: 1.0.0
  hostname:
    description:
      - Name of the host
    type: string
    version_added: 1.0.0
  technology:
    description:
      - Type of technology
    required: true
    type: string
    version_added: 1.0.0
  client:
    description:
      - Id of Account
    required: true
    type: string
    version_added: 1.0.0
  country:
    description:
      - Name of country
    required: true
    type: string
    version_added: 1.0.0
'''

# https://docs.ansible.com/ansible/devel/dev_guide/developing_modules_documenting.html#examples-block
EXAMPLES = r'''
# Required params
- name: Update credentials on Vault
  vars:
    client: '{{ blueid_shortcode | default(hostvars[inventory_hostname].client) | lower }}'
    concat_clients: "{{ (client + ','+ client_update_vault) if client_update_vault is defined and client_update_vault else client }}"
    separator: '\'
    domain: '{{ ansible_user.split(separator)[0] | lower }}'
    override_clients: "{{ concat_clients | trim | split(',') | trim | lower }}"

            override_clients: "{{ concat_clients | trim | split(',') | trim | lower }}"
  update_vault_credentials:
    secret:
      domain: '{{ domain }}'
      is_domain: '{{ True if "domain" in user_status.output else False }}'
      secret: '{{ random_password }}'
      is_controller: '{{ hostvars[inventory_hostname].domain_controller }}'
    hostname: '{{ inventory_hostname }}'
    technology: 'Windows'
    client: '{{ item }}'
    country: '{{ country | lower }}'
  with_items: '{{ override_clients }}'
  delegate_to: localhost
'''

# https://docs.ansible.com/ansible/devel/dev_guide/developing_modules_documenting.html#return-block
RETURN = r'''
msg:
  description: Information for successfully or failed
  returned: success/failed
  sample: Credentials updated successfully
  type: json
  version_added: 1.0.0
'''


def check_required_params(module):
    ''' Chequing required parameters '''

    client = module.params['client']
    country = module.params['country']
    hostname = module.params['hostname']
    secret = module.params['secret']

    # Verifying country and client
    # 1 - Country must not be None or empty, also must contain 2 characters
    # 2 - Client must not be None or empty, also must contain 3 characters
    if not country or len(country) != 2 or not client or len(client) < 3:
        module.fail_json(changed=False, msg='Missing required param: client, hostname or country')

    # Verifying required params for Windows or TSM under secret: credential, secret, path and port.
    # All of them must contain some data
    if module.params['technology'] in ['tsm']:
        if not hostname or not module.params['instance']:
            module.fail_json(changed=False, msg='Missing hostname')
        for param in ['credential', 'secret', 'path', 'port']:
            if not secret.get(param):
                module.fail_json(changed=False, msg=f"Provide the param {param}")

    # Verifying required params for Windows under secret
    # 1 - In case of domain, the item is_domain should be filled with True and the domain should contain data
    # 2 - Secret must contain the password
    # 3 - In case it's not a domain, hostname is required
    if module.params['technology'] in ['windows']:
        if not secret.get('secret') or (secret.get('is_domain') is True and not secret.get('domain')):
            module.fail_json(changed=False, msg='Missing secret or domain')
        if not hostname and secret.get('is_domain') is not True:
            module.fail_json(changed=False, msg='Missing hostname')


# This task will perform an HTTP request to get token from Vault, to perform changes on secrets
def authenticate(module):
    '''
    Returns a Vault token based on the presented credentials.
    https://www.vaultproject.io/api-docs/auth/approle#login-with-approle
    '''
    headers = {'Content-Type': 'application/json'}
    data = dumps({'role_id': module.params['vault_role_id'], 'secret_id': module.params['vault_secret_id']})
    req = post(f"{module.params['vault_url']}/v1/auth/approle/login", headers=headers, data=data, timeout=30)
    # https://developer.mozilla.org/en-US/docs/Web/HTTP/Status
    if req.status_code == 200:
        headers['X-Vault-Token'] = loads(req.content)['auth']['client_token']
        return headers

    result = {
        'changed': False,
        'msg': 'Unable to login in Vault, check assignments',
        'error_code': req.status_code,
        'error_content': req.content
    }
    module.fail_json(changed=False, msg=result)
    return None


# This function will send an HTTP request to update/create the secret on Vault
# according to the technology and data provided
def update_vault_credentials(module):
    ''' Chequing required parameters '''

    headers = authenticate(module)
    secret = module.params['secret']

    base_url = f"{module.params['vault_url']}/v1/credentials/{module.params['country']}/{module.params['client']}"
    req = None

    if module.params['technology'] in ['tsm']:
        # In case of TSM, the path must be: vault_url + /v1/credentials/country/client/application/tsm/hostname/instance
        # The secret is a json with contents: credential, secret, path, port
        url = base_url + f"/application/tsm/{module.params['hostname']}/{module.params['instance']}"
        req = post(url, headers=headers, data=dumps(secret), timeout=30)
    elif module.params['technology'] in ['windows']:
        # In case of Windows, the path must be:
        # 1 - Is domain? vault_url + /v1/credentials/country/client/connection/domain/domain_name
        # 1.2 - Is controller? vault_url +
        #                      /v1/credentials/country/client/connection/domain/domain_name/domain_controller
        # 2 - Is standalone? vault_url + /v1/credentials/country/client/connection/windows/standalone/hostname/secret
        # The secret is a json with the password only

        url = base_url + '/connection'

        if secret.get('is_domain'):
            url += f"/domain/{secret.get('domain')}"

            if secret.get('is_controller'):
                url += '/domain_controller'

            url += "/secret"
        else:
            url += f"/windows/standalone/{module.params['hostname']}/secret"

        secret_json = {'secret': secret.get('secret')}
        req = post(url, headers=headers, data=dumps(secret_json), timeout=30)

    # The execution is successful in case the status code is equal 220, 201 or 204
    if req.status_code in (200, 201, 204):
        module.exit_json(changed=False, msg='Credentials updated successfully', technology=module.params['technology'])
    else:
        # Case status code is different, module will fail with the request content
        module.fail_json(changed=False, msg='An error occurred while updating the credentials',
                         request_result=req.content, request_code=req.status_code)


def run_module():
    ''' Prepare params '''

    # the AnsibleModule object will be our abstraction working with Ansible
    module = AnsibleModule(
        argument_spec={
            'vault_url': {
              'type': 'str',
              'default': os.getenv('VAULT_ADDR', os.getenv('ANSIBLE_HASHI_VAULT_ADDR'))},
            'vault_role_id': {
              'type': 'str',
              'default': os.getenv('VAULT_ROLE_ID', os.getenv('ANSIBLE_HASHI_VAULT_ROLE_ID')),
              'no_log': True},
            'vault_secret_id': {
              'type': 'str',
              'default': os.getenv('VAULT_SECRET_ID', os.getenv('ANSIBLE_HASHI_VAULT_SECRET_ID')),
              'no_log': True},
            'client': {'type': 'str', 'required': True},
            'country': {'type': 'str', 'required': True},
            'hostname': {'type': 'str', 'required': False},
            'technology': {'type': 'str', 'required': True},
            'instance': {'type': 'str', 'required': False},
            'secret': {'type': 'dict', 'required': True, 'no_log': True}
        },
        supports_check_mode=True
    )

    # Format parameters
    for item in ('technology', 'client', 'country'):
        module.params[item] = module.params[item].lower()

    # Fail not supported technologies
    if module.params['technology'] not in ['tsm', 'windows']:
        module.fail_json(changed=False, msg="The technology is not currently supported")

    # Checking params
    check_required_params(module)

    # Updating credentials
    update_vault_credentials(module)


def main():
    ''' Execute run module '''
    run_module()


if __name__ == '__main__':
    main()
