# -*- coding: utf-8 -*-

# Copyright (c) 2024, Kyndryl Inc.
# These rules has been disabled for legacy Python support


""" Module format and documentation
https://docs.ansible.com/ansible/latest/dev_guide/developing_modules_documenting.html
"""

import os
import sys
from copy import copy
import subprocess  # nosec
from ansible.module_utils.basic import AnsibleModule

# pylint: disable=broad-except,too-many-try-statements,compare-to-zero
# https://docs.ansible.com/ansible/devel/dev_guide/developing_modules_documenting.html#documentation-block
DOCUMENTATION = r'''
---
module: tsm_prov
short_description: Provision and take actions on user IDs in TSM server
version_added: 1.0
description:
    - Provision user IDs in TSM server
author:
    - Felipe Gomes Souza (fgsouza@kyndryl.com)
options:
    tsm_user:
        description:
            - "The C(tsm_user) used to connect to TSM Server using C(dsmadmc) utility"
        required: true
        type: str
        version_added: 1.0
    tsm_password:
        description:
            - "The C(tsm_password) used to connect to TSM Server using C(dsmadmc) utility"
        required: true
        type: str
        version_added: 1.0
    instance:
        description:
            - "The C(instance) used by C(tsm_user) to connect to TSM Server"
        required: true
        type: str
        version_added: 1.0
    action:
        description:
            - "The action to be performed in the TSM server."
        required: true
        type: str
        version_added: 1.0
    user_name:
        description:
            - "The name of the user that will be affected."
        required: true
        type: str
        version_added: 1.0
    user_password:
        description:
            - "The password of the user that will be affected."
        type: str
        version_added: 1.0
    user_contact:
        description:
            - "The contact (gecos) of the user that will be affected."
        type: str
        version_added: 1.0
    user_classes:
        description:
            - "The classes (group) of the user that will be affected."
        type: str
        version_added: 1.0
'''

EXAMPLES = r'''
- name: TSM provision and actios module
  tsm_prov:
    tsm_user='{{ user_id }}'
    tsm_password='{{ user_password }}'
    instance='{{ tsm_instance }}'
    action='{{ json.action }}'
    user_name='{{ json.user }}'
    user_password='{{ json.password }}'
    user_contact='{{ json.gecos }}'
    user_classes='{{ json.group }}'
'''

# https://docs.ansible.com/ansible/devel/dev_guide/developing_modules_documenting.html#return-block
RETURN = r''' # '''


def terminate(module, **arguments):
    """ This is a wrapper for Ansible module JSON output """
    # Hide sensitive data from Ansible logs
    module.no_log_values = []
    for key, item in module.argument_spec.items():
        if item.get('no_log', False):
            if item['type'] not in ('dict', 'list'):
                module.no_log_values.append(copy(module.params[key]))
            module.params[key] = 'VALUE_SPECIFIED_IN_NO_LOG_PARAMETER'
    module.no_log_values = list(set(module.no_log_values))

    if arguments.get('changed', False) or not arguments.get('failed', False):
        module.exit_json(**arguments)
    else:
        module.fail_json(**arguments)
    sys.exit()


def check_params(module, actions):
    """ Checking params """

    # Used to check if the action informed is allowed
    allowed_actions = actions
    # Used to check if user_classes is informed when action is one of the below
    group_dependent = ["add_group", "remove_group"]
    # Used to check if user_password is informed when action is one of the below
    password_dependent = ["reset_app_password", "reset_password", "create_user"]
    # Used to check if user_contact is informed when action is one of the below
    contact_dependent = ["create_user"]

    # Perform validations
    if module.params['action'] not in allowed_actions:
        # terminate(module, failed=True, msg=f'Action {module.params["action"]} is not allowed')
        terminate(module, failed=True, msg='Action {} is not allowed'.format(module.params["action"]))
    elif module.params['action'] in group_dependent and not module.params["user_classes"]:
        # terminate(module, failed=True, msg=f'Missing user_classes option for action: {module.params["action"]}')
        terminate(module, failed=True, msg='Missing user_classes option for action: {}'.format(module.params["action"]))
    elif module.params['action'] in password_dependent and not module.params["user_password"]:
        # terminate(module, failed=True, msg=f'Missing user_password option for action: {module.params["action"]}')
        terminate(module, failed=True, msg='Missing user_password option for action: {}'.format(module.params["action"]))
    elif module.params['action'] in contact_dependent and not module.params["user_contact"]:
        # terminate(module, failed=True, msg=f'Missing user_contact option for action: {module.params["action"]}')
        terminate(module, failed=True, msg='Missing user_contact option for action: {}'.format(module.params["action"]))


def find_client_path(module):
    """ Find dsmadmc client path """
    try:
        default_paths = ['/usr/bin/dsmadmc',
                         '/cygdrive/c/Program Files (x86)/Tivoli/TSM/baclient/dsmadmc.exe',
                         '/cygdrive/c/Program Files/Tivoli/TSM/baclient/dsmadmc.exe',
                         '/opt/tivoli/tsm/client/ba/bin/dsmadmc',
                         '/opt/tivoli/tsm/client/ba/bin64/dsmadmc',
                         '/usr/tivoli/tsm/client/ba/bin/dsmadmc',
                         '/usr/tivoli/tsm/client/ba/bin64/dsmadmc',
                         '/Library/Application Support/tivoli/tsm/client/ba/bin/dsmadmc',
                         '/Library/Application Support/tivoli/tsm/client/ba/bin64/dsmadmc'
                         ]

        for path in default_paths:
            if os.path.isfile(path):
                return path

        terminate(module, failed=True, msg='No dsmadmc client found on endpoint')
    except Exception as error:
        # msg_fail = f'An exception occured while finding dsmadmc client path: {error}'
        msg_fail = 'An exception occured while finding dsmadmc client path: {}'.format(error)
        terminate(module, failed=True, msg=msg_fail)

    return ''


def check_commands(dsmadmc_path, module, command_check):
    """ Check TSM connection """
    stdout = ''
    stderr = ''
    try:
        # command = [dsmadmc_path,
        #            f'-id={module.params["tsm_user"]}',
        #            f'-password={module.params["tsm_password"]}',
        #            f'-se={module.params["instance"]}',
        #            '-dataonly=yes',
        #            f'"{command_check}"']
        command = [dsmadmc_path,
                   '-id={}'.format(module.params["tsm_user"]),
                   '-password={}'.format(module.params["tsm_password"]),
                   '-se={}'.format(module.params["instance"]),
                   '-dataonly=yes',
                   '"{}"'.format(command_check)]

        # In this case, Popen is about subprocess
        # pylint: disable=consider-using-with
        process = subprocess.Popen(' '.join(command),
                                   shell=True,
                                   stdout=subprocess.PIPE,
                                   stderr=subprocess.PIPE,
                                   universal_newlines=True
                                   )  # nosec

        stdout, stderr = process.communicate()
    except Exception as error:
        # msg_fail = f'An exception occured while communicating with the server: {error}'
        msg_fail = 'An exception occured while communicating with the server: {}'.format(error)
        terminate(module, failed=True, msg=msg_fail, client_path=dsmadmc_path)

    if process.returncode != 0:
        if stdout:
            terminate(module, failed=True, msg='Unable to stablish a connection to the server', stdout=stdout)
        if stderr:
            terminate(module, failed=True, msg='Unable to stablish a connection to the server', stderr=stderr)

    return stdout


def run_command(dsmadmc_path, module):
    """ Run """
    stdout = ''
    stderr = ''
    try:
        # command = [dsmadmc_path,
        #            f'-id={module.params["tsm_user"]}',
        #            f'-password={module.params["tsm_password"]}',
        #            f'{module.params["action"]}']
        command = [dsmadmc_path,
                   '-id={}'.format(module.params["tsm_user"]),
                   '-password={}'.format(module.params["tsm_password"]),
                   '{}'.format(module.params["action"])]

        # In this case, Popen is about subprocess
        # pylint: disable=consider-using-with
        process = subprocess.Popen(' '.join(command),
                                   shell=True,
                                   stdout=subprocess.PIPE,
                                   stderr=subprocess.PIPE,
                                   universal_newlines=True
                                   )  # nosec
        stdout, stderr = process.communicate()
    except Exception as error:
        # msg_fail = f'An error occured while trying to execute the action: {error}'
        msg_fail = 'An error occured while trying to execute the action: {}'.format(error)
        terminate(module, failed=True, msg=msg_fail, client_path=dsmadmc_path)

    is_already = "is already"

    if process.returncode in {10, 11} or is_already in stdout:
        terminate(module, changed=False, msg='Action executed but no action was taken', stdout=stdout)

    if process.returncode != 0:
        if stdout:
            terminate(module, failed=True, msg="An error occured while trying to execute the action", stdout=stdout)
        if stderr:
            terminate(module, failed=True, msg="An error occured while trying to execute the action", stderr=stderr)
    else:
        terminate(module, changed=True, msg='Action executed successfully', stdout=stdout)


def run_module():
    """ Module """

    # Define  which arguments should be passed to the module
    module_args = {
        'tsm_user': {'type': 'str', 'required': True, 'no_log': True},
        'tsm_password': {'type': 'str', 'required': True, 'no_log': True},
        'instance': {'type': 'str', 'required': True},
        'action': {'type': 'str', 'required': True, 'no_log': True},
        'user_name': {'type': 'str', 'required': True, 'no_log': True},
        'user_password': {'type': 'str', 'no_log': True},
        'user_contact': {'type': 'str'},
        'user_classes': {'type': 'str'}
    }

    # the AnsibleModule object will be our abstraction working with Ansible
    # this includes instantiation, a couple of common attr would be the
    # args/params passed to the execution, as well as if the module
    # supports check mode
    module = AnsibleModule(
        argument_spec=module_args,
        supports_check_mode=True
    )

    check_schedule = "SELECT COUNT(*) FROM ADMIN_SCHEDULES WHERE CHG_ADMIN"
    # check_schedule += f" = '{module.params['user_name']}'"
    check_schedule += " = '{}'".format(module.params['user_name'])

    # Create specific checking commands
    checking_commands = {
        'connection': 'select server_name from status',
        'check_schedule': check_schedule
    }

    # Used to transform the command based on the action provided
    actions = {
        'create_user': "-se={instance} REGISTER ADMIN {user_name} {user_password} CONTACT='\"{user_contact}\"' forcepwreset=YES".format(
            instance=module.params['instance'],
            user_name=module.params['user_name'],
            user_password=module.params['user_password'],
            user_contact=module.params['user_contact']
        ),
        'reset_password': "-se={instance} UPDATE ADMIN {user_name} {user_password} forcepwreset=YES".format(
            instance=module.params['instance'],
            user_name=module.params['user_name'],
            user_password=module.params['user_password']
        ),
        'reset_app_password': "-se={instance} UPDATE ADMIN {user_name} {user_password} sessionsec=trans".format(
            instance=module.params['instance'],
            user_name=module.params['user_name'],
            user_password=module.params['user_password']
        ),
        'add_group': "-se={instance} GRANT AUTHORITY {user_name} CLASSES={user_classes}".format(
            instance=module.params['instance'],
            user_name=module.params['user_name'],
            user_classes=module.params['user_classes']
        ),
        'remove_group': "-se={instance} REVOKE AUTHORITY {user_name} CLASSES={user_classes}".format(
            instance=module.params['instance'],
            user_name=module.params['user_name'],
            user_classes=module.params['user_classes']
        ),
        'unlock_user': "-se={instance} UNLOCK ADMIN {user_name}".format(
            instance=module.params['instance'],
            user_name=module.params['user_name']
        ),
        'enable_user': "-se={instance} UNLOCK ADMIN {user_name}".format(
            instance=module.params['instance'],
            user_name=module.params['user_name']
        ),
        'remove_user': "-se={instance} REMOVE ADMIN {user_name}".format(
            instance=module.params['instance'],
            user_name=module.params['user_name']
        ),
        'disable_user': "-se={instance} LOCK ADMIN {user_name}".format(
            instance=module.params['instance'],
            user_name=module.params['user_name']
        )
    }

    # Check action and required params
    check_params(module, actions)

    # Validate if dsmadmc is installed and save in client_path
    dsmadmc_path = find_client_path(module)

    temp_action = module.params['action']

    # replace the value of action with the value from the action command
    module.params['action'] = actions[module.params['action']]

    # Check connection with provided user and password and other
    # commands checking before execute an action
    check_commands(dsmadmc_path, module, checking_commands['connection'])

    # Validating the action "remove_user" before execute this command
    # need check if has records at table schedule for the user
    # if have, cannot execute these command
    if temp_action == 'remove_user':
        result = check_commands(dsmadmc_path, module, checking_commands['check_schedule']).strip()

        if int(result) > 0:
            # msg = f'The user cannot be removed, because has {result} records in the schedule table.'
            msg = 'The user cannot be removed, because has {} records in the schedule table.'.format(result)
            terminate(module, failed=True, msg=msg)

    # Run password reset
    run_command(dsmadmc_path, module)


def main():
    """ Run Ansible module
    https://docs.ansible.com/ansible/latest/dev_guide/developing_locally.html
    """
    run_module()


# Check if this is being run directly or is being imported into another module
if __name__ == '__main__':
    main()
