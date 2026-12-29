#!/usr/bin/env ksh

## @file
## @author Cleber Jose Campos Martins <cleberm@kyndryl.com>
## @copyright (C) Copyright Kyndryl Inc. 2024. All Rights Reserved.
## @version if applicable, provide information
## @brief To execute UAT activities for Oracle database on UNIX environments.(AIX, LINUX and HPUX)
## @details
##
## @par Purpose
##
## To execute UAT activities for Oracle database
##
##
## @note
## This library is implemented for korn shell. Prior versions of
## bash will probably fail at interpreting that code.
## @note
## The shell is supposed to run with strict mode, which mean that unused
## variables will fail, inline pipeline with error will also fail if
## some program exit and any error will abort its execution.
##
## Requires Sudo: (x) Yes () No
## Requires Ansible Pre-Reqs: (x) Yes () No

################################################################################
# Licensed Materials - Property of Kyndryl                                     #
# (C) Copyright Kyndryl Inc. 2024. All Rights Reserved.                        #
################################################################################
#    Filename: oracle_uc1.ksh
# Description: To execute UAT activities for Oracle database
#              Oracle Database suported version 9 and above.
#              Oracle Multitenant architecture supported.
#   Reference: <if you have an official or proved solution, provide the reference here>
#       Input:
#              <DATABASE>  <USERNAME>  <ACTION> <PWD/ROLE>
#
#                 <DATABASE> can be just ORACLE_SID or ORACLE_SID:PLUGGABLE if its a pluggable database.
#                 <USERNAME> username which will suffer the action.
#                 <ACTION>   create_user, reset_password, unlock_user, remove_user, disable_user, add_role or remove_role.
#                 <PWD>      if ACTION is create_user or reset_password, the fourth argument will be the password.
#                 <ROLE>     if ACTION is add_role or remove_role, the fourth argument will be the ROLE to be added or removed.
#      Output: "<date-time> RC=0 Successfully completed" for successfully execution  or "<date-time> RC=1 - Fail - <ERROR MESSAGE>" for failed execution.
#       Usage:
#               oracle_uc1.ksh <ORACLE_SID>:<PLUGGABLE>  <USERNAME>  create_user		PWD
#               oracle_uc1.ksh <ORACLE_SID>:<PLUGGABLE>  <USERNAME>  reset_password	    PWD
#               oracle_uc1.ksh <ORACLE_SID>:<PLUGGABLE>  <USERNAME>  unlock_user
#               oracle_uc1.ksh <ORACLE_SID>:<PLUGGABLE>  <USERNAME>  remove_user
#               oracle_uc1.ksh <ORACLE_SID>:<PLUGGABLE>  <USERNAME>  disable_user
#               oracle_uc1.ksh <ORACLE_SID>:<PLUGGABLE>  <USERNAME>  add_role	        ROLE
#               oracle_uc1.ksh <ORACLE_SID>:<PLUGGABLE>  <USERNAME>  remove_role	    ROLE
#     Pre-req:  to have a Oracle database active.
#      Author: Cleber Jose Campos Martins <cleberm@kyndryl.com>
#    Releases:
################################################################################
#
## Global variables
#################

## @var String ORACLE_HOME
## @brief Contains the ORACLE_HOME directory
## @details The content of this variable will be used as
## by check_instance_owner()
## The function check_oracle_home() will use it to return oracle home path found on oratab file
ORACLE_HOME=''
export ORACLE_HOME

## @var String ORACLE_SID
## @brief Contains the Oracle Instance Name
## @details The content of this variable will be used
## by handle_arguments() , check_oracle_sid(), check_oracle_home() and check_instance()
## The function check_oracle_sid() will use it to return the correct instance name found on oratab file
ORACLE_SID=''
export ORACLE_SID

## @var String INSTANCE_OWNER
## @brief Contains the Instance Owner
## @details The content of this variable will be used
## by run_query(), run_dml()
## Those function will execute SQL text in database
INSTANCE_OWNER='UNKNOWN'
export INSTANCE_OWNER

## @var String SQL
## @brief Contains the SQL text
## @details The content of this variable will be used
## by run_query(), run_dml()
## Those function will execute SQL text in database
SQL=''
export SQL

## @var String LD_LIBRARY_PATH
## @brief Contains the LD_LIBRARY_PATH text
## @details The content of this variable will be used
## by run_query(), run_dml()
## Those function will execute SQL text in database
LD_LIBRARY_PATH=''
export LD_LIBRARY_PATH

## @var String LIBPATH
## @brief Contains the LIBPATH
## @details The content of this variable will be used
## by run_query(), run_dml()
## Those function will execute SQL text in database
LIBPATH=''
export LIBPATH

## @var String TEMPORARY_TABLESPACE
## @brief Contains the name of temporary tablespaces
## @details The content of this variable will be used
## by run_query(), run_dml(), main()
## Will be used to create the final SQL to be executed
TEMPORARY_TABLESPACE=''
export TEMPORARY_TABLESPACE

## @var String PLUGGABLE_STATEMENT
## @brief Contains the SQL statement to "set container" if its a pluggable database
## @details The content of this variable will be used
## by run_query(), run_dml()
## Those function will execute before others statements
PLUGGABLE_STATEMENT=''
export PLUGGABLE_STATEMENT

## @var String OUTPUT
## @brief Contains the result of SQL execution
## @details The content of this variable will be used
## by run_query(), run_dml()
## Those function will execute SQL put the result in OUTPUT
OUTPUT=''
export OUTPUT

## @var String IS_ASM
## @brief Contains TRUE (it is an ASM instance) / FALSE (it isnt an ASM instance)
## @details The content of this variable will be used
## by main(), run_query(), run_dml()
## Those function will execute statements according instance type.
IS_ASM="FALSE"
export IS_ASM

## @var String LOG_OPTION
## @brief Contains the NOLOG(no log), LOG(log printed as echo), LOG_FILE(log print in a file)
## @details The content of this variable will be used
## by message_log()
## This function will print log according LOG_OPTION
LOG_OPTION='LOG_FILE'
export LOG_OPTION

## @var String LOG_FILE
## @brief Contains the log file name
## @details The content of this variable will be used
## by message_log()
## Those function will print all log in this file
LOG_FILE=/tmp/oracle_uc1.log
export LOG_FILE


## @var String LOG_DATE
## @brief Contains the current date/time
## @details The content of this variable will be used
## by message_log()
## Those function will print date/time in log
LOG_DATE=$(date +"%d/%m/%Y-%H:%M:%S")
export LOG_DATE


## @fn message_log()
## @brief Deal with messages. Print in log file, echo or do nothing. According LOG_OPTION
## @param Text message
message_log()
{
    if test -z "${PASSWORD}" ; then
        PASSWORD_REPLACE="yyyyyyyy"
    else
        PASSWORD_REPLACE=$(echo "$PASSWORD")
    fi
    if test "${LOG_OPTION}" = "LOG"; then
        echo  "${LOG_DATE} ${1}"  | sed "s/${PASSWORD_REPLACE}/xxxxxxx/g"
        if echo "${1}" | grep -q -i "RC="; then
            echo  "${LOG_DATE} ${1}"  | sed "s/${PASSWORD_REPLACE}/xxxxxxx/g"
        fi
    elif test "${LOG_OPTION}" = "LOG_FILE"; then
        echo "${LOG_DATE}  ${1}"  | sed "s/${PASSWORD_REPLACE}/xxxxxxx/g" >> ${LOG_FILE}
        if echo "${1}" | grep -q -i "RC="; then
            echo  "${LOG_DATE} ${1}"  | sed "s/${PASSWORD_REPLACE}/xxxxxxx/g"
        fi
    fi
}

## @fn show_parameters()
## @brief Print script arguments
show_parameters()
{
    echo  "------------------------------------"
    echo  "Format: "
    echo  " "
    echo  "   oracle_uc1.ksh   <ORACLE_SID>:<PLUGGABLE>  USER  create_user		PWD"
    echo  "   oracle_uc1.ksh   <ORACLE_SID>:<PLUGGABLE>  USER  reset_password	PWD"
    echo  "   oracle_uc1.ksh   <ORACLE_SID>:<PLUGGABLE>  USER  unlock_user"
    echo  "   oracle_uc1.ksh   <ORACLE_SID>:<PLUGGABLE>  USER  remove_user"
    echo  "   oracle_uc1.ksh   <ORACLE_SID>:<PLUGGABLE>  USER  disable_user"
    echo  "   oracle_uc1.ksh   <ORACLE_SID>:<PLUGGABLE>  USER  add_role		    ROLE"
    echo  "   oracle_uc1.ksh   <ORACLE_SID>:<PLUGGABLE>  USER  remove_role		ROLE"
    echo  "------------------------------------"
    echo  ""
    exit 1
}

## @fn get_oracle_variables()
## @brief Set ORACLE variables
get_oracle_variables()
{
    if test -f /var/opt/oracle/oratab ; then
        ORATAB=/var/opt/oracle/oratab; export ORATAB
    elif test -f /etc/oratab ; then
        ORATAB=/etc/oratab; export ORATAB
    else
        message_log "RC=1 - Fail - ORATAB not found."
        exit 1
    fi
    ORACLE_HOME=$(sed /^#/d ${ORATAB} | grep -w "${ORACLE_SID}:" | awk -F: '{print $2}'); export ORACLE_HOME
    LD_LIBRARY_PATH=${ORACLE_HOME}/lib:/usr/lib; export LD_LIBRARY_PATH
    LIBPATH=$LD_LIBRARY_PATH; export LIBPATH
    PATH=$PATH:${ORACLE_HOME}/bin; export PATH
    if test -d "${ORACLE_HOME}" -a -d "${ORACLE_HOME}/bin"; then
        message_log "ORACLE_HOME (${ORACLE_HOME}) ok"
    else
        message_log "RC=1 - Fail - ORACLE_HOME (${ORACLE_HOME}) NOT found."
        exit 1
    fi
}

## @fn check_oracle_process()
## @brief Check if there are ORACLE processes active and set INSTANCE_OWNER variable
check_oracle_process()
{
    if  test "${IS_ASM}" = "TRUE"  ; then
        if test -z "$(ps -ef | grep -i "asm_smon_${ORACLE_SID}" | grep -v 'grep')"; then
            message_log "RC=1 - Fail - Oracle Process NOT found."
            exit 1
        fi
        INSTANCE_OWNER=$(ps -ef| grep -i "asm_smon_${ORACLE_SID}" | grep -v 'grep' | awk '{print $1}')
    else
        if test -z "$(ps -ef | grep -i "ora_pmon_${ORACLE_SID}" | grep -v 'grep')"; then
            message_log "RC=1 - Fail - Oracle Process NOT found."
            exit 1
        fi
        INSTANCE_OWNER=$(ps -ef| grep -i "ora_pmon_${ORACLE_SID}" | grep -v 'grep' | awk '{print $1}')
    fi
}

## @fn run_query()
## @brief Run query on oracle and set OUTPUT variable. It will fail if ORA- message was found.
run_query() {
    PRE_QUERY="set serverout on timing OFF head off pages 0 feed off echo off VERIFY OFF "
    if  test "${IS_ASM}" = "TRUE"  ; then
        OUTPUT="$(printf '%s\nSET PAGESIZE 0 FEEDBACK OFF VERIFY OFF HEADING OFF ECHO OFF\n%s\n%s;' "${PRE_QUERY}" "${PLUGGABLE_STATEMENT}" "${SQL}" | su "${INSTANCE_OWNER}" -c '${ORACLE_HOME}/bin/sqlplus -s "/ as sysasm"' 2>&1)"
    else
        OUTPUT="$(printf '%s\nSET PAGESIZE 0 FEEDBACK OFF VERIFY OFF HEADING OFF ECHO OFF\n%s\n%s;' "${PRE_QUERY}" "${PLUGGABLE_STATEMENT}" "${SQL}" | su "${INSTANCE_OWNER}" -c '${ORACLE_HOME}/bin/sqlplus -s "/ as sysdba"' 2>&1)"
    fi
    if test "$?" -gt '0'; then
        message_log "RC=1 - Fail - SQLPLUS ERROR - $OUTPUT"
        exit 1
    fi
    if echo "${OUTPUT}" | grep -q -i "ORA-"; then
        message_log "RC=1 - Fail - ERROR - $OUTPUT"
        exit 1
    fi
}

## @fn run_query()
## @brief Run dml statement on oracle and set OUTPUT variable. It will fail if ORA- message was found.
run_dml() {
    if  test "${IS_ASM}" = "TRUE"  ; then
        OUTPUT="$(printf 'SET PAGESIZE 0 FEEDBACK OFF VERIFY OFF HEADING OFF ECHO OFF\n%s;'  "${SQL}" | su "${INSTANCE_OWNER}" -c '${ORACLE_HOME}/bin/sqlplus -s "/ as sysasm"' 2>&1)"
    else
        OUTPUT="$(printf 'SET PAGESIZE 0 FEEDBACK OFF VERIFY OFF HEADING OFF ECHO OFF\n%s;'  "${SQL}" | su "${INSTANCE_OWNER}" -c '${ORACLE_HOME}/bin/sqlplus -s "/ as sysdba"' 2>&1)"
    fi
    if test "$?" -gt '0'; then
        message_log "RC=1 - Fail - SQLPLUS ERROR - $OUTPUT"
        exit 1
    fi
    if echo "${OUTPUT}" | grep -q -i "ORA-"; then
        message_log "RC=1 - Fail - ERROR - $OUTPUT"
        exit 1
    fi
}


## @fn get_temporary_tablespace()
## @brief Get temporary tablespace and set TEMPORARY_TABLESPACE variable
get_temporary_tablespace()
{
    SQL="
        set serverout on timing OFF head off pages 0 feed off echo off VERIFY OFF
        DECLARE
            TMP_TABLESPACE VARCHAR2(100);
        BEGIN
            SELECT tablespace_name INTO  TMP_TABLESPACE FROM
                (SELECT sum(bytes)/1024/1024 megas, tablespace_name  FROM dba_temp_files D	GROUP BY tablespace_name ORDER BY 1 desc)
            WHERE rownum<2;
            DBMS_OUTPUT.put_line(TMP_TABLESPACE);
        END;
/
exit;
"
    run_query
    TEMPORARY_TABLESPACE=$OUTPUT
}

## @fn get_default_tablespace()
## @brief Get Default tablespace and set DEFAULT_TABLESPACE variable
get_default_tablespace()
{
    SQL="
        set serverout on timing OFF head off pages 0 feed off echo off VERIFY OFF
        DECLARE
            TBS_DEFAULT VARCHAR2(100);
        BEGIN
            BEGIN
                SELECT tablespace_name INTO TBS_DEFAULT FROM
                    (SELECT sum(d.bytes)/1024/1024 megas, d.tablespace_name  FROM dba_data_files D
                    WHERE  d.tablespace_name IN (select distinct default_tablespace from dba_users)
                    AND d.tablespace_name not in ('SYSTEM','SYSAUX' )
                    group by d.tablespace_name ORDER BY 1 desc)
                    WHERE rownum<2;
                DBMS_OUTPUT.put_line(TBS_DEFAULT);
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    SELECT tablespace_name  INTO TBS_DEFAULT  FROM
                        (SELECT sum(d.bytes)/1024/1024 megas, d.tablespace_name  FROM dba_data_files D
                        WHERE  d.tablespace_name not in ('SYSTEM','SYSAUX' )
                        group by d.tablespace_name ORDER BY 1 desc)
                        WHERE rownum<2;
                    DBMS_OUTPUT.put_line(TBS_DEFAULT);
            END;
        END;
/
exit;
"
    run_query
    DEFAULT_TABLESPACE=$OUTPUT
}

## @fn  get_profile()
## @brief Get profile and set PROFILE variable
get_profile()
{
    SQL="
        set serverout on timing OFF head off pages 0 feed off echo off VERIFY OFF
        DECLARE
            prof VARCHAR2(100);
        BEGIN
            SELECT profile INTO prof FROM
            (SELECT  count(*), profile FROM dba_users WHERE PROFILE LIKE 'IBM%' GROUP BY profile ORDER BY 1 DESC)
            WHERE rownum<2;
            DBMS_OUTPUT.put_line(prof);
            EXCEPTION
                WHEN NO_DATA_FOUND THEN DBMS_OUTPUT.put_line('DEFAULT');
        END;
/
exit;
"
    run_query
    PROFILE=$OUTPUT
}


## @fn main()
## @brief Main function.
## @details This function will call all others.
## @return will be "<date-time> RC=0 Successfully completed" or "<date-time> RC=1 - Fail - <ERROR MESSAGE>"
main()
{
    if [ "$#" -lt 3 ] ; then
        show_parameters
    fi
    USER=$2
    ACTION=$3
    case ${ACTION} in
        "CREATE_USER")      ACTION="create_user";;
        "UNLOCK_USER")      ACTION="unlock_user";;
        "RESET_PASSWORD")   ACTION="reset_password";;
        "REMOVE_USER")      ACTION="remove_user";;
        "DISABLE_USER")     ACTION="disable_user";;
        "ADD_ROLE")         ACTION="add_role";;
        "REMOVE_ROLE")      ACTION="remove_role";;
        "CHANGE_LABEL")     ACTION="change_label";;
    esac

    ORACLE_SID=$(echo "$1" | awk -F: '{print $1}')
    PLUG_DATABASE=$(echo "$1" | awk -F: '{print $2}')
    if test -z  "$PLUG_DATABASE" ; then
        PLUGGABLE_STATEMENT=""
    else
        PLUGGABLE_STATEMENT="ALTER session SET container = ${PLUG_DATABASE};"
    fi
    if test -z "$(echo "$ORACLE_SID" | grep '+ASM')"; then
        IS_ASM="FALSE"
    else
        IS_ASM="TRUE"
    fi

    if  test "${ACTION}" = 'create_user'  -o "${ACTION}" = 'reset_password' ; then
        PASSWORD=$4
        if test -z "${PASSWORD}" ; then
            message_log "RC=1 - Fail - Argument PASSWORD missing."
            exit 1
        fi
    elif test "${ACTION}" = 'add_role' -o "${ACTION}" = 'remove_role' ; then
        ROLE=$4
        if test -z "${ROLE}" ; then
            message_log "RC=1 - Fail - Argument ROLE missing."
            exit 1
        fi
    elif test "${ACTION}" = 'change_label' ; then
        message_log "RC=0 Successfully completed"
        exit 0
    elif test "${ACTION}" != 'remove_user' -a  "${ACTION}" != 'unlock_user' -a "${ACTION}" != 'disable_user'; then
        message_log "RC=1 - Fail - ACTION not valid (create_user/unlock_user/reset_password/remove_user/disable_user/add_role/remove_role)"
        exit 1
    fi
    message_log "
        ----- variables ------
        ORACLE_SID=${ORACLE_SID}
        PLUGGABLE=${PLUG_DATABASE}
        USER=${USER}
        ACTION=${ACTION}
        ROLE=${ROLE}"

    check_oracle_process
    get_oracle_variables
    PRE_QUERY=' '
    message_log "
        ORACLE_HOME=$ORACLE_HOME
        INSTANCE_OWNER=$INSTANCE_OWNER"
    case ${ACTION} in
        "create_user")
            if  test "${IS_ASM}" = "TRUE"  ; then
                ACTION_STATEMENT='CREATE USER '${USER}' IDENTIFIED BY "'${PASSWORD}'" ACCOUNT UNLOCK'
            else
                get_temporary_tablespace
                get_default_tablespace
                get_profile
                ACTION_STATEMENT='CREATE USER '${USER}' IDENTIFIED BY "'${PASSWORD}'" DEFAULT TABLESPACE '${DEFAULT_TABLESPACE}' TEMPORARY TABLESPACE '${TEMPORARY_TABLESPACE}' PROFILE '${PROFILE}'  ACCOUNT UNLOCK'
            fi;;
        "unlock_user")      ACTION_STATEMENT='ALTER  USER '${USER}'  ACCOUNT UNLOCK';;
        "reset_password")   ACTION_STATEMENT='ALTER  USER '${USER}' IDENTIFIED BY "'${PASSWORD}'" ACCOUNT UNLOCK';;
        "remove_user")      ACTION_STATEMENT='DROP   USER '${USER}' ';;
        "disable_user")     ACTION_STATEMENT='ALTER  USER '${USER}' ACCOUNT LOCK';;
        "add_role")         ACTION_STATEMENT='GRANT '${ROLE}' TO   '${USER}' ';;
        "remove_role")      ACTION_STATEMENT='REVOKE '${ROLE}' FROM '${USER}' ';;
    esac

    SQL="   WHENEVER SQLERROR EXIT SQL.SQLCODE;
     ${PLUGGABLE_STATEMENT}
     ${ACTION_STATEMENT};
    "
    message_log "
        ---------------------------------------------
        ${SQL}
        ---------------------------------------------"
    run_dml
    message_log "RC=0 Successfully completed"
    exit 0
}

main "$@"
