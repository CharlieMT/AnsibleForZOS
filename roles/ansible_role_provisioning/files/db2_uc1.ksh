#!/usr/bin/env ksh
## @file
## @author Cleber Jose Campos Martins <cleberm@kyndryl.com>, David Romero dos Santos Fachini <davidrf@kyndryl.com>
## @copyright (C) Copyright Kyndryl Inc. 2024. All Rights Reserved.
## @version if applicable, provide information
## @brief To execute UAT activities for DB2 database on UNIX environments.(AIX, LINUX and HPUX)
## @details
## @par Purpose
##
## To execute UAT activities for DB2 database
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
#    Filename: uat_db2.ksh
# Description: To execute UAT activities for DB2 database
#   Reference: <if you have an official or proved solution, provide the reference here>
#       Input:
#              <DATABASE>  <USERNAME>  <ACTION> <PWD/ROLE>
#
#                 <DATABASE> can be <DB2_INSTANCE:DATABASE>
#                 <USERNAME> username which will suffer the action.
#                 <ACTION>   create_user, reset_password, unlock_user, remove_user, disable_user, add_role or remove_role.
#
#                            create_user     grant a CONNECT privilege
#                            remove_user     remove all privileges
#                            reset_password  not supported for db2 users
#                            unlock_user     not supported for db2 users
#                            disable_user    not supported for db2 users
#
#                 <PWD>      if ACTION is create_user or reset_password, the fourth argument will be the password.
#                 <ROLE>     if ACTION is add_role or remove_role, the fourth argument will be the ROLE to be added or removed.
#      Output: "<date-time> RC=0 Successfully completed" for successfully execution  or "<date-time> RC=1 - Fail - <ERROR MESSAGE>" for failed execution.
#       Usage:
#               uat_db2.ksh <DB2_INSTANCE:DATABASE>  <USERNAME>  create_user		PWD
#               uat_db2.ksh <DB2_INSTANCE:DATABASE>  <USERNAME>  remove_user
#               uat_db2.ksh <DB2_INSTANCE:DATABASE>  <USERNAME>  add_role	        ROLE
#               uat_db2.ksh <DB2_INSTANCE:DATABASE>  <USERNAME>  remove_role	    ROLE
#          not supported for db2 users:
#               uat_db2.ksh <DB2_INSTANCE:DATABASE>  <USERNAME>  reset_password	    PWD
#               uat_db2.ksh <DB2_INSTANCE:DATABASE>  <USERNAME>  unlock_user
#               uat_db2.ksh <DB2_INSTANCE:DATABASE>  <USERNAME>  disable_user
#     Pre-req:  to have a DB2 database active.
#      Author: Cleber Jose Campos Martins <cleberm@kyndryl.com>, David Romero dos Santos Fachini <davidrf@kyndryl.com>
#    Releases:
################################################################################

#
## Global variables
#################

## @var String DB2SYSC
## @brief Contains the DB2SYSC process info
DB2SYSC=''
export DB2SYSC

## @var String DB2_INSTANCE
## @brief Contains the DB2_INSTANCE name
DB2_INSTANCE=''
export DB2_INSTANCE

## @var String DATABASE
## @brief Contains the DATABASE name
DATABASE=''
export DATABASE

## @var String FINAL_STATEMENT
## @brief Contains the FINAL_STATEMENT that will be executed on database
FINAL_STATEMENT=''
export FINAL_STATEMENT

## @var String STATEMENT
## @brief Contains the STATEMENT that will be executed on database
STATEMENT=''
export STATEMENT=''

## @var String OUTPUT
## @brief Contains the result of SQL execution
OUTPUT=''
export OUTPUT

## @var String OUTPUT2
## @brief Contains the result of SQL execution
OUTPUT2=''
export OUTPUT2

## @var String LOG_OPTION
## @brief Contains the NOLOG(no log), LOG(log printed as echo), LOG_FILE(log print in a file)
LOG_OPTION='LOG_FILE'
export LOG_OPTION

## @var String LOG_FILE
## @brief Contains the log file name
LOG_FILE=/tmp/uat_db2.log
export LOG_FILE

## @var String LOG_DATE
## @brief Contains the current date/time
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
        PASSWORD_REPLACE="${PASSWORD}"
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
    echo  "   uat_db2.ksh   <DB2_INSTANCE:DATABASE>  USER  create_user		PWD"
    echo  "   uat_db2.ksh   <DB2_INSTANCE:DATABASE>  USER  remove_user"
    echo  "   uat_db2.ksh   <DB2_INSTANCE:DATABASE>  USER  add_role		    ROLE"
    echo  "   uat_db2.ksh   <DB2_INSTANCE:DATABASE>  USER  remove_role		ROLE"
    echo  " not supported for db2 users:"
    echo  "   uat_db2.ksh   <DB2_INSTANCE:DATABASE>  USER  reset_password	PWD"
    echo  "   uat_db2.ksh   <DB2_INSTANCE:DATABASE>  USER  unlock_user"
    echo  "   uat_db2.ksh   <DB2_INSTANCE:DATABASE>  USER  disable_user"
    echo  "------------------------------------"
    echo  ""
    exit 1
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
    DB2_INSTANCE=$(echo "$1" | awk -F: '{print $1}')
    DATABASE=$(echo "$1" | awk -F: '{print $2}')
    if test -z "${DATABASE}" ; then
        message_log "RC=1 - Fail - Database Name not set."
        exit 1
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
    esac
    #Check if its running (ps)
    DB2SYSC=$(ps -ef|grep db2sysc|grep -i "${DB2_INSTANCE}" | grep -v grep | awk '{print $1}' |tail -1)
    if test "$(echo "${DB2SYSC}"|tr '[:lower:]' '[:upper:]')" = "$(echo "${DB2_INSTANCE}"|tr '[:lower:]' '[:upper:]')"  ; then
        DB2_INSTANCE="${DB2SYSC}"
        DB2_HOME=$(grep -E "^$DB2_INSTANCE:" /etc/passwd | awk -F: '{print $(NF-1)}')
        if test -n "${DB2_HOME}" -a -x "${DB2_HOME}/sqllib/bin/db2ilist"; then
            instances="$instances ${DB2_HOME}/sqllib/bin/db2ilist"
        else
            message_log "DB2_HOME=${DB2_HOME}"
            message_log "RC=1 db2ilist binary not found."
            exit 1
        fi
    else
        message_log "DB2SYSC=${DB2SYSC}
            DB2_INSTANCE=${DB2_INSTANCE}"
        message_log "RC=1 db2sysc process not found."
        exit 1
    fi
    message_log "DB2_HOME=${DB2_HOME}
    DB2SYSC=${DB2SYSC}"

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
    elif test "${ACTION}" != 'remove_user' -a  "${ACTION}" != 'unlock_user' -a "${ACTION}" != 'disable_user'; then
        message_log "RC=1 - Fail - ACTION not valid (create_user/unlock_user/reset_password/remove_user/disable_user/add_role/remove_role)"
        exit 1
    fi
    message_log "
        ----- variables ------
        DB2_INSTANCE=${DB2_INSTANCE}
        DB2_HOME=${DB2_HOME}
        USER=${USER}
        ACTION=${ACTION}
        ROLE=${ROLE}"
    # checking if it's a role
    FINAL_STATEMENT="
        ${DB2_HOME}/sqllib/bin/db2 \"connect to ${DATABASE}\";
        ${DB2_HOME}/sqllib/bin/db2 \" select 'rolename ' || rolename from syscat.roles \";
        ${DB2_HOME}/sqllib/bin/db2 \"terminate\";"
    OUTPUT=$(su - "${DB2_INSTANCE}" -c  "${FINAL_STATEMENT}")
    if echo "${OUTPUT}" | grep -q -i "rolename ${ROLE}"; then
        ROLE="ROLE ${ROLE}"
    else
        ROLE="${ROLE} on database"
    fi
    case ${ACTION} in
        "create_user")      STATEMENT="GRANT CONNECT on database TO user ${USER}";;
        "unlock_user")
            message_log "RC=1 - Fail - unlock_user not supported for db2 users"
            exit 1;;
        "reset_password")
            message_log "RC=1 - Fail - reset_password not supported for db2 users"
            exit 1;;
        "remove_user")
            STATEMENT="
                        select '${DB2_HOME}/sqllib/bin/db2 REVOKE ROLE '||rtrim(rolename)||' FROM USER '||rtrim(grantee) from syscat.roleauth where grantee = upper('${USER}') UNION ALL
                        select '${DB2_HOME}/sqllib/bin/db2 REVOKE '||(CASE CONTROLAUTH WHEN 'Y' THEN 'CONTROL' WHEN 'N' THEN 'ALL' END)||' ON '||rtrim(tabschema)||'.'||rtrim(tabname)||' FROM '||(CASE GRANTEETYPE WHEN 'G' THEN 'GROUP' WHEN 'U' THEN 'USER' WHEN 'R' THEN 'ROLE' END)||' '||rtrim(grantee) from syscat.tabauth where grantee = upper('${USER}') ";;
        "disable_user")
            message_log "RC=1 - Fail - disable_user not supported for db2 users"
            exit 1;;
        "add_role")         STATEMENT="GRANT  ${ROLE}  TO user ${USER}";;
        "remove_role")      STATEMENT="REVOKE ${ROLE}  FROM user ${USER}";;
    esac

    FINAL_STATEMENT="
        ${DB2_HOME}/sqllib/bin/db2 \"connect to ${DATABASE}\";
        ${DB2_HOME}/sqllib/bin/db2 \" ${STATEMENT} \";
        ${DB2_HOME}/sqllib/bin/db2 \"terminate\";"
    message_log "
        ---------------------------------------------
        ${FINAL_STATEMENT}
        ---------------------------------------------"
    OUTPUT=$(su - "${DB2_INSTANCE}" -c  "${FINAL_STATEMENT}")
    if test "$?" -gt '0'; then
        message_log "RC=1 - Fail - db2 ERROR - ${OUTPUT}"
        exit 1
    fi
    if echo "${OUTPUT}" | grep -q -i "SQLSTATE="; then
        message_log "RC=1 - Fail - ERROR - ${OUTPUT}"
        exit 1
    fi
    message_log "
        ---------------------------------------------
        ${OUTPUT}
        ---------------------------------------------"
    if test "${ACTION}" = 'remove_user' ; then
        ## gathering DBAUTH grants SELECT
        FINAL_STATEMENT="
            ${DB2_HOME}/sqllib/bin/db2 \"connect to ${DATABASE}\";
            ${DB2_HOME}/sqllib/bin/db2 \"SELECT 'case when '|| COLNAME || '='||chr(39)||'Y'||chr(39)||' then '||chr(39)||REPLACE(COLNAME,'AUTH','')|| ','||chr(39)|| ' else '||chr(39)||chr(39)||' end ||' FROM SYSCAT.COLUMNS WHERE TABSCHEMA='SYSCAT' AND TABNAME='DBAUTH' AND COLNAME LIKE '%AUTH'\"
            ${DB2_HOME}/sqllib/bin/db2 \"terminate\";"
        message_log "
            --------------remove statement1---------------
            ${FINAL_STATEMENT}
            ---------------------------------------------"
        OUTPUT2=$(su - "${DB2_INSTANCE}" -c  "${FINAL_STATEMENT}")
        if test "$?" -gt '0'; then
            message_log "RC=1 - Fail - db2 ERROR - ${OUTPUT2}"
            exit 1
        fi
        if echo "${OUTPUT2}" | grep -q -i "SQLSTATE="; then
            message_log "RC=1 - Fail - ERROR - ${OUTPUT2}"
            exit 1
        fi
        OUTPUT2=$(echo "${OUTPUT2}" | grep "case when "|sed 's/^[ \t]*//;s/[ \t]*$//')
        FINAL_STATEMENT="
            ${DB2_HOME}/sqllib/bin/db2 \"connect to ${DATABASE}\";
            ${DB2_HOME}/sqllib/bin/db2 \"select 'REVOKE '||${OUTPUT2}
            ' on database FROM USER '||grantee from syscat.dbauth where grantee IN upper('${USER}')\"
            ${DB2_HOME}/sqllib/bin/db2 \"terminate\";"
        message_log "
            --------------remove statement2---------------
            ${FINAL_STATEMENT}
            ---------------------------------------------"
        OUTPUT2=$(su - "${DB2_INSTANCE}" -c  "${FINAL_STATEMENT}")
        if test "$?" -gt '0'; then
            message_log "RC=1 - Fail - db2 ERROR - ${OUTPUT2}"
            exit 1
        fi
        if echo "${OUTPUT2}" | grep -q -i "SQLSTATE="; then
            message_log "RC=1 - Fail - ERROR - ${OUTPUT2}"
            exit 1
        fi
        ## role and tab privs
        OUTPUT=$(echo "${OUTPUT}" | grep "REVOKE "|sed 's/^[ \t]*//;s/[ \t]*$//')
        OUTPUT2=$(echo "${OUTPUT2}" | grep "REVOKE "|sed 's/^[ \t]*//;s/[ \t]*$//'|sed 's/, on database/ on database/')
        FINAL_STATEMENT="
            ${DB2_HOME}/sqllib/bin/db2 \"connect to ${DATABASE}\";
            ${OUTPUT}
            ${DB2_HOME}/sqllib/bin/db2 \"${OUTPUT2}\";
            ${DB2_HOME}/sqllib/bin/db2 \"terminate\";"
        message_log "
            --------------remove statement3---------------
            ${FINAL_STATEMENT}
            ---------------------------------------------"
        OUTPUT2=$(su - "${DB2_INSTANCE}" -c  "${FINAL_STATEMENT}")
        if test "$?" -gt '0'; then
            message_log "RC=1 - Fail - db2 ERROR - ${OUTPUT2}"
            exit 1
        fi
        if echo "${OUTPUT2}" | grep -q -i "SQLSTATE="; then
            message_log "RC=1 - Fail - ERROR - ${OUTPUT2}"
            exit 1
        fi
        message_log "output2= ${OUTPUT2}"
        ## tabprivs ALL , after revoke CONTROL ########
        STATEMENT="
            select '${DB2_HOME}/sqllib/bin/db2 REVOKE '||(CASE CONTROLAUTH WHEN 'Y' THEN 'CONTROL' WHEN 'N' THEN 'ALL' END)||' ON '||rtrim(tabschema)||'.'||rtrim(tabname)||' FROM '||(CASE GRANTEETYPE WHEN 'G' THEN 'GROUP' WHEN 'U' THEN 'USER' WHEN 'R' THEN 'ROLE' END)||' '||rtrim(grantee) from syscat.tabauth where grantee = upper('${USER}') "
        FINAL_STATEMENT="
            ${DB2_HOME}/sqllib/bin/db2 \"connect to ${DATABASE}\";
            ${DB2_HOME}/sqllib/bin/db2 \"${STATEMENT}\";
            ${DB2_HOME}/sqllib/bin/db2 \"terminate\";"
        message_log "
            --------------remove statement4---------------
            ${FINAL_STATEMENT}
            ---------------------------------------------"
        OUTPUT=$(su - "${DB2_INSTANCE}" -c  "${FINAL_STATEMENT}")
        if test "$?" -gt '0'; then
            message_log "RC=1 - Fail - db2 ERROR - ${OUTPUT}"
            exit 1
        fi
        if echo "${OUTPUT}" | grep -q -i "SQLSTATE="; then
            message_log "RC=1 - Fail - ERROR - ${OUTPUT}"
            exit 1
        fi
        message_log "output= ${OUTPUT}"
        OUTPUT=$(echo "${OUTPUT}" | grep "REVOKE "|sed 's/^[ \t]*//;s/[ \t]*$//')
        FINAL_STATEMENT="
            ${DB2_HOME}/sqllib/bin/db2 \"connect to ${DATABASE}\";
            ${OUTPUT}
            ${DB2_HOME}/sqllib/bin/db2 \"terminate\";"
        message_log "
            --------------remove statement5---------------
            ${FINAL_STATEMENT}
            ---------------------------------------------"
        OUTPUT=$(su - "${DB2_INSTANCE}" -c  "${FINAL_STATEMENT}")
        if test "$?" -gt '0'; then
            message_log "RC=1 - Fail - db2 ERROR - ${OUTPUT}"
            exit 1
        fi
        if echo "${OUTPUT}" | grep -q -i "SQLSTATE="; then
            message_log "RC=1 - Fail - ERROR - ${OUTPUT}"
            exit 1
        fi
        message_log "output2= ${OUTPUT}"

    fi
    message_log "${OUTPUT}"
    message_log "RC=0 Successfully completed"
    exit 0
}

main "$@"
