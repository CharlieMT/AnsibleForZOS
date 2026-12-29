#!powershell

#
## PowerShell Option
#################
#Requires -Version 2
Set-StrictMode -Version 2
# Set Error Action to Stop
$ErrorActionPreference = 'Stop'

## @file
## @author Cleber Jose Campos Martins <cleberm@kyndryl.com>
## @copyright (C) Copyright Kyndryl Inc. 2024. All Rights Reserved.
## @version if applicable, provide information
## @brief execute UAT activities for Oracle database
## @details
##
## @par Purpose
##
## To execute UAT activities for Oracle database
##
## @note
## This library is implemented for powershell version 2+. Prior versions of
## powershell will probably fail at interpreting that code.
## @note
## The powershell is supposed to run with strict mode, which mean that prohibits
## references to uninitialized variables, prohibits references to non-existent
## properties of an object, prohibits function calls that use the syntax for
## calling methods and also prohibits a variable without a name (${}) causing
## failure of the running script
##
## Requires Sudo: () Yes (x) No
## Requires Ansible Pre-Reqs: (x) Yes () No

################################################################################
# Licensed Materials - Property of Kyndryl                                     #
# (C) Copyright Kyndryl Inc. 2024. All Rights Reserved.                        #
################################################################################
#    Filename: oracle_uc1.ps1
# Description: To execute UAT activities for Oracle database
#              Oracle Database suported version 9 and above.
#              Oracle Multitenant architecture supported.
#   Reference: This script was coded bases on versions for AIX/LINUX
#       Input:
#              <DATABASE>  <USERNAME>  <ACTION> <PWD/ROLE>
#
#                 <DATABASE> can be just ORACLE_SID or ORACLE_SID:PLUGGABLE if its a pluggable database.
#                 <USERNAME> username wich will suffer the action.
#                 <ACTION>   create_user, reset_password, unlock_user, remove_user, disabel_user, add_role or remove_role.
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
#     Pre-req:  to have a Oracle database active and use a user in ORA_DBA group or administrator.
#      Author: Cleber Jose Campos Martins <cleberm@kyndryl.com>
#    Releases: <none>
################################################################################

## @fn show_parameters()
## @brief Print script arguments
function show_parameters {
  "       Input:
              <DATABASE>  <USERNAME>  <ACTION> <PWD/ROLE>
                 <DATABASE> can be just ORACLE_SID or ORACLE_SID:PLUGGABLE if its a pluggable database.
                 <USERNAME> username wich will suffer the action.
                 <ACTION>   create_user, reset_password, unlock_user, remove_user, disabel_user, add_role or remove_role.
                 <PWD>      if ACTION is create_user or reset_password, the fourth argument will be the password.
                 <ROLE>     if ACTION is add_role or remove_role, the fourth argument will be the ROLE to be added or removed.
    Usage:
               oracle_uc1.ps1 <ORACLE_SID>:<PLUGGABLE>  <USERNAME>  create_user		PWD
               oracle_uc1.ps1 <ORACLE_SID>:<PLUGGABLE>  <USERNAME>  reset_password  PWD
               oracle_uc1.ps1 <ORACLE_SID>:<PLUGGABLE>  <USERNAME>  unlock_user
               oracle_uc1.ps1 <ORACLE_SID>:<PLUGGABLE>  <USERNAME>  remove_user
               oracle_uc1.ps1 <ORACLE_SID>:<PLUGGABLE>  <USERNAME>  disable_user
               oracle_uc1.ps1 <ORACLE_SID>:<PLUGGABLE>  <USERNAME>  add_role	    ROLE
               oracle_uc1.ps1 <ORACLE_SID>:<PLUGGABLE>  <USERNAME>  remove_role	    ROLE"
}

## @fn message_log()
## @brief Deal with messages. Print in log message
## @param Text message
function message_log {
  Param ( [string]$MESSAGE  )
  $MESSAGE2 = (${MESSAGE}).Replace( "$script:PASSWORD","XXXXXXXX")
  "$script:LOG_DATE ${MESSAGE2}"  >> $script:LOGFILE
  if ($MESSAGE2 -like '*RC=*') {
    "$script:LOG_DATE ${MESSAGE2}"
  }
}
## @fn execute_sql()
## @brief execute_sql function.

function execute_sql {
  try {
    if  ( $script:IS_ASM -eq "TRUE") {
      $script:OUTPUT = $script:SQL | sqlplus -silent / as sysasm
    } else  {
      $script:OUTPUT = $script:SQL | sqlplus -silent / as sysdba
    }
    if ($script:OUTPUT -like '*ORA-*') {
      message_log $script:SQL
      message_log "RC=1 - Fail - SQLPLUS ERROR - $OUTPUT"
      exit 1
    }
  }
  catch {
    message_log "RC=1 - Fail - ERROR - $OUTPUT"
    exit 1
  }
}

## @fn get_temporary_tablespace()
## @brief Get temporary tablespace and set TEMPORARY_TABLESPACE variable
function get_temporary_tablespace {
  $script:SQL = @"
        set serverout on timing OFF head off pages 0 feed off echo off VERIFY OFF
        $script:PLUGGABLE_STATEMENT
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
"@
  execute_sql
  $script:TEMPORARY_TABLESPACE=$script:OUTPUT
}

## @fn get_default_tablespace()
## @brief Get Default tablespace and set DEFAULT_TABLESPACE variable
function get_default_tablespace {
  $script:SQL = @"
        set serverout on timing OFF head off pages 0 feed off echo off VERIFY OFF
        $script:PLUGGABLE_STATEMENT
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
"@
  execute_sql
  $script:DEFAULT_TABLESPACE=$script:OUTPUT
}

## @fn  get_profile()
## @brief Get profile and set PROFILE variable
function get_profile {
  $script:SQL = @"
        set serverout on timing OFF head off pages 0 feed off echo off VERIFY OFF
        $script:PLUGGABLE_STATEMENT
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
"@
  execute_sql
  $script:PROFILE=$script:OUTPUT
}

## @fn main()
## @brief main function.

function main {
  $ErrorActionPreference = 'Continue'
  $script:LOG_DATE       = Get-date -Format dd-MM-yyyy.HHmmss ### used in log filename
  $script:SQL            = ''
  $script:PASSWORD       = 'xxxxxxxx'
  $script:ROLE           = ''
  $script:PLUG_DATABASE  = ''
  $ErrorActionPreference = 'SilentlyContinue'
  $script:LOGFILE        = "c:\temp\oracle_uc1.txt"
  $null = New-Item -Path $script:LOGFILE -ItemType File
  #------ ARGUMENTS
  if ($args.count -lt 3 ) {
    show_parameters
  } else {
    $script:USER          = $args[1].ToUpper()
    $script:ACTION        = $args[2].ToUpper()
    $script:ORACLE_SID    = ($args[0]).split(":")[0]
    $script:PLUG_DATABASE = ($args[0]).split(":")[1]
    if ($null -ine $script:PLUG_DATABASE) {
      $script:PLUGGABLE_STATEMENT = "ALTER session SET container = $script:PLUG_DATABASE;"
    } else {
      $script:PLUGGABLE_STATEMENT = ''
    }
    if ($script:ACTION -eq "CREATE_USER" -or $script:ACTION -eq "RESET_PASSWORD") {
      $script:PASSWORD = $args[3].trim()
      if ($args.count -lt 4 ) {
        message_log "RC=1 - Fail - Argument PASSWORD missing."
        exit 1
      }
    } elseif ($script:ACTION -eq "ADD_ROLE" -or $script:ACTION -eq "REMOVE_ROLE") {
      $script:ROLE = $args[3].trim()
      if ($args.count -lt 4 ) {
        message_log "RC=1 - Fail - Argument ROLE missing."
        exit 1
      }
    } elseif ($script:ACTION -eq "CHANGE_LABEL") {
      message_log "RC=0 Successfully completed"
      exit 0
    } elseif ($script:ACTION -isnot "REMOVE_USER" -and $script:ACTION -isnot "UNLOCK_USER" -and $script:ACTION -isnot "DISABLE_USER") {
      message_log "RC=1 - Fail - ACTION not valid (create_user/unlock_user/reset_password/remove_user/disable_user/add_role/remove_role)"
      exit 1
    }
    $script:HOMES_SIDS     = ''
    $script:HOMES_SIDS     = (Get-CimInstance -class win32_service | Where-Object {$_.name -eq "OracleService${ORACLE_SID}"} | Select-Object PathName).PathName.replace("\bin\ORACLE.EXE", "|")
    $ErrorActionPreference = 'Continue'
    if ($script:HOMES_SIDS -eq '') {
      message_log "RC=1 - Fail - Service Not found"
      exit 1
    } else {
      $env:ORACLE_SID  = ($script:HOMES_SIDS).split("|")[1].trim()
      $env:ORACLE_HOME = ($script:HOMES_SIDS).split("|")[0].trim()
      $env:PATH        = "$env:ORACLE_HOME\bin;" + $env:PATH
      message_log "oracle_home = ${env:ORACLE_HOME}  sid= $env:ORACLE_SID"
      if ($env:ORACLE_SID -like '+ASM*') {
        $script:IS_ASM = "TRUE"
      } else {
        $script:IS_ASM = "FALSE"
      }
      switch (${ACTION} ) {
        "CREATE_USER" {
          if  ( $script:IS_ASM -eq "TRUE") {
            $script:ACTION_STATEMENT='CREATE USER '+ $script:USER + ' IDENTIFIED BY "' + $script:PASSWORD + '" ACCOUNT UNLOCK'
          } else {
            get_temporary_tablespace
            get_default_tablespace
            get_profile
            $script:ACTION_STATEMENT='CREATE USER ' + $script:USER + ' IDENTIFIED BY "' + $script:PASSWORD + '" DEFAULT TABLESPACE ' + $script:DEFAULT_TABLESPACE + ' TEMPORARY TABLESPACE ' + $script:TEMPORARY_TABLESPACE + ' PROFILE ' + $script:PROFILE + '  ACCOUNT UNLOCK'
          }
        }
        "UNLOCK_USER"    {
          $script:ACTION_STATEMENT='ALTER  USER ' + $script:USER + '  ACCOUNT UNLOCK'
        }
        "RESET_PASSWORD" {
          $script:ACTION_STATEMENT='ALTER  USER ' + $script:USER + ' IDENTIFIED BY "' + $script:PASSWORD + '" ACCOUNT UNLOCK'
        }
        "REMOVE_USER"    {
          $script:ACTION_STATEMENT='DROP   USER ' + $script:USER + ' '
        }
        "DISABLE_USER"   {
          $script:ACTION_STATEMENT='ALTER  USER ' + $script:USER + ' ACCOUNT LOCK'
        }
        "ADD_ROLE"       {
          $script:ACTION_STATEMENT='GRANT ' + $script:ROLE + ' TO   ' + $script:USER + ' '
        }
        "REMOVE_ROLE"    {
          $script:ACTION_STATEMENT='REVOKE ' + $script:ROLE + ' FROM ' + $script:USER + ' '
        }
      }
      message_log "
        ----- variables ------
        ORACLE_SID=$env:ORACLE_SID
        PLUGGABLE=$script:PLUG_DATABASE
        USER=$script:USER
        ACTION=$script:ACTION
        ROLE=$script:ROLE"
      $script:SQL = "  WHENEVER SQLERROR EXIT SQL.SQLCODE;
        $script:PLUGGABLE_STATEMENT
        $script:ACTION_STATEMENT;"
      message_log "---------------------------------------------"
      message_log $script:SQL
      message_log "---------------------------------------------"
      execute_sql
      message_log "RC=0 Successfully completed"
    exit 0
    }
  }
}
###############################################################################
# Will call main() with arguments passed on command line.
# If the script doesn't need arguments, you can safely remove "@args" and keep
# only main
main @args
