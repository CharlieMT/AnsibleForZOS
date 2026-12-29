#!powershell

#
## PowerShell Option
#################
#Requires -Version 2
Set-StrictMode -Version 2
# Set Error Action to Stop
$ErrorActionPreference = 'Stop'

## @file
## @author Cleber Jose Campos Martins <cleberm@kyndryl.com>, David Romero dos Santos Fachini <davidrf@kyndryl.com>
## @copyright (C) Copyright Kyndryl Inc. 2024. All Rights Reserved.
## @version if applicable, provide information
## @brief execute UAT activities for DB2 database
## @details
## @par Purpose
##
## To execute UAT activities for DB2 database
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
#    Filename: uat_db2.ps1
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
#               uat_db2.ps1 <DB2_INSTANCE:DATABASE>  <USERNAME>  create_user		PWD
#               uat_db2.ps1 <DB2_INSTANCE:DATABASE>  <USERNAME>  remove_user
#               uat_db2.ps1 <DB2_INSTANCE:DATABASE>  <USERNAME>  add_role	        ROLE
#               uat_db2.ps1 <DB2_INSTANCE:DATABASE>  <USERNAME>  remove_role	    ROLE
#          not supported for db2 users:
#               uat_db2.ps1 <DB2_INSTANCE:DATABASE>  <USERNAME>  reset_password	    PWD
#               uat_db2.ps1 <DB2_INSTANCE:DATABASE>  <USERNAME>  unlock_user
#               uat_db2.ps1 <DB2_INSTANCE:DATABASE>  <USERNAME>  disable_user
#     Pre-req:  to have a DB2 database active.
#      Author: Cleber Jose Campos Martins <cleberm@kyndryl.com>, David Romero dos Santos Fachini <davidrf@kyndryl.com>
#    Releases:
################################################################################


## @fn show_parameters()
## @brief Print script arguments
function show_parameters {
  "       Input:
                <DATABASE>  <USERNAME>  <ACTION> <PWD/ROLE>
                  <DATABASE> can be <DB2_INSTANCE:DATABASE>
                  <USERNAME> username wich will suffer the action.
                  <ACTION>   create_user, reset_password, unlock_user, remove_user, disabel_user, add_role or remove_role.
                              create_user     grant a CONNECT privilege
                              remove_user     remove all privileges
                              reset_password  not supported for db2 users
                              unlock_user     not supported for db2 users
                              disable_user    not supported for db2 users
                  <PWD>      if ACTION is create_user or reset_password, the fourth argument will be the password.
                  <ROLE>     if ACTION is add_role or remove_role, the fourth argument will be the ROLE to be added or removed.
          Usage:
                  uat_db2.ps1 <DB2_INSTANCE:DATABASE>  <USERNAME>  create_user		PWD
                  uat_db2.ps1 <DB2_INSTANCE:DATABASE>  <USERNAME>  remove_user
                  uat_db2.ps1 <DB2_INSTANCE:DATABASE>  <USERNAME>  add_role	        ROLE
                  uat_db2.ps1 <DB2_INSTANCE:DATABASE>  <USERNAME>  remove_role	    ROLE
              not supported for db2 users:
                  uat_db2.ps1 <DB2_INSTANCE:DATABASE>  <USERNAME>  reset_password	    PWD
                  uat_db2.ps1 <DB2_INSTANCE:DATABASE>  <USERNAME>  unlock_user
                  uat_db2.ps1 <DB2_INSTANCE:DATABASE>  <USERNAME>  disable_user"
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
  message_log "---------------------------------------------"
  message_log " $script:DB2_HOME\bin\db2 -tx `"connect to  $script:DATABASE`""
  message_log " $script:DB2_HOME\bin\db2 -tx `"$script:SQL`""
  message_log " $script:DB2_HOME\bin\db2 -tx `"terminate`""
  try {
    set-item -path env:DB2INSTANCE -value "$script:DB2_INSTANCE"
    set-item -path env:DB2CLP -value "**$$**"
    set-item -path env:PATH -value "$script:DB2_HOME\bin"
    db2 -tx "connect to  $script:DATABASE" > $script:TEMPFILE1
    db2 -tx "$script:SQL" >> $script:TEMPFILE1
    db2 -tx "terminate" >> $script:TEMPFILE1
    (Get-Content $script:TEMPFILE1) | Where-Object {$_.trim() -ne "" } | Set-Content $script:TEMPFILE1
    Get-Content $script:TEMPFILE1 >> $script:LOGFILE
    message_log "---------------------------------------------"
  }
  catch {
    #linter correction: PSAvoidUsingPositionalParameters Cmdlet 'message_log' has positional parameter.
    # $Error[0]
    # message_log "RC=1 - Fail - ERROR -" + $Error[0]
    $error_message = "RC=1 - Fail - ERROR -" + $Error[0]
    message_log $error_message
    remove_temp_files
    exit 1
  }
  $script:FINDERRORS = Select-String -Path  $script:TEMPFILE1  -Pattern "SQLSTATE="
  if ($null -ne $script:FINDERRORS ) {
    message_log "RC=1 - Fail - ERROR - $(Select-String -Path  $script:TEMPFILE1  -Pattern "SQL" | ForEach-Object {$_.Line})"
    remove_temp_files
    exit 1
  } else {
    message_log "Executed."
  }
}

## @fn execute_sql_block()
## @brief execute_sql_block function. Execute content of $script:TEMPFILE1 put output to $script:TEMPFILE1

function execute_sql_block {
  # Trim $script:TEMPFILE1 and add ';' to end of each line  > $script:TEMPFILE2
  (Get-Content  $script:TEMPFILE1) | ForEach-Object { $_.trim()} | Set-Content $script:TEMPFILE1
  (Get-Content  $script:TEMPFILE1) | ForEach-Object { $_ + ';' } | Set-Content $script:TEMPFILE2
  message_log "---------------------------------------------"
  message_log " $script:DB2_HOME\bin\db2 -tx `"connect to  $script:DATABASE`""
  message_log " $script:DB2_HOME\bin\db2 -txf $script:TEMPFILE2"
  Get-Content $script:TEMPFILE2 >> $script:LOGFILE
  message_log " $script:DB2_HOME\bin\db2 -tx `"terminate`""
  try {
    set-item -path env:DB2INSTANCE -value "$script:DB2_INSTANCE"
    set-item -path env:DB2CLP -value "**$$**"
    set-item -path env:PATH -value "$script:DB2_HOME\bin"
    db2 -tx  "connect to  $script:DATABASE" > $script:TEMPFILE1
    db2 -txf "$script:TEMPFILE2" >> $script:TEMPFILE1
    db2 -tx  "terminate" >> $script:TEMPFILE1
    (Get-Content $script:TEMPFILE1) | Where-Object {$_.trim() -ne "" } | Set-Content $script:TEMPFILE1
    Get-Content $script:TEMPFILE1 >> $script:LOGFILE
    message_log "---------------------------------------------"
  }
  catch {
    #linter correction: PSAvoidUsingPositionalParameters Cmdlet 'message_log' has positional parameter.
    # $Error[0]
    # message_log "RC=1 - Fail - ERROR -" + $Error[0]
    $error_message = "RC=1 - Fail - ERROR -" + $Error[0]
    message_log $error_message
    remove_temp_files
    exit 1
  }
  $script:FINDERRORS = Select-String -Path  $script:TEMPFILE1  -Pattern "SQLSTATE="
  if ($null -ne $script:FINDERRORS ) {
    message_log "RC=1 - Fail - ERROR - $(Select-String -Path  $script:TEMPFILE1  -Pattern "SQL" | ForEach-Object {$_.Line})"
    remove_temp_files
    exit 1
  } else {
    message_log "Executed."
  }
}

## @fn check_role()
## @brief check_role function. Check if is a role

function check_role {
  $script:SQL= "Select 'rolename ' || rolename from syscat.roles"
  execute_sql
  $script:FINDROLE = Select-String -Path  $script:TEMPFILE1  -Pattern "rolename $script:ROLE"
  if ($null -ne $script:FINDROLE ) {
    $script:ROLE="ROLE $script:ROLE"
  } else {
    $script:ROLE="$script:ROLE on database"
  }
}

## @fn execute_remove_user()
## @brief execute_remove_user function. Remov all privileges from a user
function execute_remove_user {
  $script:SQL = @"
  select ' REVOKE ROLE '||rtrim(rolename)||' FROM USER '||rtrim(grantee) from syscat.roleauth where grantee = upper('$script:USER') UNION ALL
  select ' REVOKE '||(CASE CONTROLAUTH WHEN 'Y' THEN 'CONTROL' WHEN 'N' THEN 'ALL' END)||' ON '||rtrim(tabschema)||'.'||rtrim(tabname)||' FROM '||(CASE GRANTEETYPE WHEN 'G' THEN 'GROUP' WHEN 'U' THEN 'USER' WHEN 'R' THEN 'ROLE' END)||' '||rtrim(grantee) from syscat.tabauth where grantee = upper('$script:USER')
"@
  execute_sql
  Select-String -Path  $script:TEMPFILE1  -Pattern "REVOKE" | ForEach-Object {$_.Line} > $script:TEMPFILE2
  $script:SQL = "SELECT 'case when '|| COLNAME || '='||chr(39)||'Y'||chr(39)||' then '||chr(39)||REPLACE(COLNAME,'AUTH','')|| ','||chr(39)|| ' else '||chr(39)||chr(39)||' end ||' FROM SYSCAT.COLUMNS WHERE TABSCHEMA='SYSCAT' AND TABNAME='DBAUTH' AND COLNAME LIKE '%AUTH'"
  execute_sql
  Select-String -Path  $script:TEMPFILE1  -Pattern "case when" | ForEach-Object {$_.Line} > $script:TEMPFILE3
  " select 'REVOKE '|| " > $script:TEMPFILE1
  Get-Content $script:TEMPFILE3 >> $script:TEMPFILE1
  "' on database FROM USER '||grantee from syscat.dbauth where grantee IN upper('$script:USER')" >> $script:TEMPFILE1
  # Remove blank lines, Trim $script:TEMPFILE1 and add ' ' to end of each line
  (Get-Content $script:TEMPFILE1) | Where-Object {$_.trim() -ne "" } | Set-Content $script:TEMPFILE1
  (Get-Content  $script:TEMPFILE1) | ForEach-Object { $_.trim()} | Set-Content $script:TEMPFILE1
  (Get-Content  $script:TEMPFILE1) | ForEach-Object { $_ + ' ' } | Set-Content $script:TEMPFILE1
  $script:SQL = Get-Content $script:TEMPFILE1
  execute_sql
  (Select-String -Path  $script:TEMPFILE1  -Pattern "REVOKE") | ForEach-Object {$_.Line} >> $script:TEMPFILE2
  (Get-Content $script:TEMPFILE2).Replace(", on"," on") > $script:TEMPFILE1
  # Execute content of $script:TEMPFILE1 put output to $script:TEMPFILE1
  execute_sql_block
  ### Remove ALL privileges
  $script:SQL = "select ' REVOKE '||(CASE CONTROLAUTH WHEN 'Y' THEN 'CONTROL' WHEN 'N' THEN 'ALL' END)||' ON '||rtrim(tabschema)||'.'||rtrim(tabname)||' FROM '||(CASE GRANTEETYPE WHEN 'G' THEN 'GROUP' WHEN 'U' THEN 'USER' WHEN 'R' THEN 'ROLE' END)||' '||rtrim(grantee) from syscat.tabauth where grantee = upper('$script:USER') "
  execute_sql
  (Select-String -Path  $script:TEMPFILE1  -Pattern "REVOKE") | ForEach-Object {$_.Line} > $script:TEMPFILE2
  Get-Content $script:TEMPFILE2 > $script:TEMPFILE1
  # Execute content of $script:TEMPFILE1 put output to $script:TEMPFILE1
  execute_sql_block

}

## @fn remove_temp_files()
## @brief remove_temp_files function. Remove tempfiles
function remove_temp_files {
  if (Test-Path $script:TEMPFILE1) {
    Remove-Item $script:TEMPFILE1
  }
  if (Test-Path $script:TEMPFILE2) {
    Remove-Item $script:TEMPFILE2
  }
  if (Test-Path $script:TEMPFILE3) {
    Remove-Item $script:TEMPFILE3
  }
}
## @fn main()
## @brief main function.

function main {
  $ErrorActionPreference = 'Continue'
  $script:LOG_DATE       = Get-date -Format dd-MM-yyyy.HHmmss ### used in log filename
  $script:SQL            = ''
  $script:PASSWORD       = 'xxxxxxxx'
  $script:ROLE           = ''
  $script:DATABASE  = ''
  $ErrorActionPreference = 'SilentlyContinue'
  $script:LOGFILE        = "c:\temp\uat_db2.txt"
  $script:TEMPFILE1       = "c:\temp\uat_db2_1.tmp"
  $script:TEMPFILE2       = "c:\temp\uat_db2_2.tmp"
  $script:TEMPFILE3       = "c:\temp\uat_db2_3.tmp"
  $null = New-Item -Path $script:LOGFILE -ItemType File
  #------ ARGUMENTS
  if ($args.count -lt 3 ) {
    show_parameters
  } else {
    $script:USER          = $args[1].ToUpper()
    $script:ACTION        = $args[2].ToUpper()
    $script:DB2_INSTANCE    = ($args[0]).split(":")[0]
    $script:DATABASE = ($args[0]).split(":")[1]
    $script:VALIDATIONS = @("CREATE_USER", "UNLOCK_USER", "RESET_PASSWORD", "REMOVE_USER", "DISABLE_USER", "ADD_ROLE", "REMOVE_ROLE")

    if (-not ($script:VALIDATIONS -contains $script:ACTION)) {
      message_log "RC=1 - Fail - ACTION not valid (create_user/unlock_user/reset_password/remove_user/disable_user/add_role/remove_role)"
      remove_temp_files
      exit 1
    }
    if ($null -eq $script:DATABASE) {
      message_log "RC=1 - Fail - Database Name not set."
      remove_temp_files
      exit 1
    }
    if ($script:ACTION -eq "CREATE_USER" -or $script:ACTION -eq "RESET_PASSWORD") {
      $script:PASSWORD = $args[3].trim()
      if ($args.count -lt 4 ) {
        message_log "RC=1 - Fail - Argument PASSWORD missing."
        remove_temp_files
        exit 1
      }
    } elseif ($script:ACTION -eq "ADD_ROLE" -or $script:ACTION -eq "REMOVE_ROLE") {
      $script:ROLE = $args[3].trim()
      if ($args.count -lt 4 ) {
        message_log "RC=1 - Fail - Argument ROLE missing."
        remove_temp_files
        exit 1
      }
    } elseif ($script:ACTION -ne "REMOVE_USER" -and $script:ACTION -ne "UNLOCK_USER" -and $script:ACTION -ne "DISABLE_USER") {
      message_log "RC=1 - Fail - ACTION not valid (create_user/unlock_user/reset_password/remove_user/disable_user/add_role/remove_role)"
      remove_temp_files
      exit 1
    }
    $script:DB2SYSC     = ''
    $script:DB2SYSC     = (Get-CimInstance -class win32_service|where-object {$_.pathname -like "*db2syscs.exe" -and $_.name -like $script:DB2_INSTANCE  }|select-object -expandproperty name).split("-")[0].trim()
    $ErrorActionPreference = 'Continue'
    if ($script:DB2SYSC -eq '') {
      message_log "RC=1 - Fail - Service Not found"
      remove_temp_files
      exit 1
    } else {
      $script:DB2_HOME = (Get-CimInstance -class win32_service|where-object {$_.pathname -like "*db2syscs.exe" -and $_.name -like $script:DB2_INSTANCE }|select-object -expandproperty pathname )
      $script:DB2_HOME = ("$script:DB2_HOME" -split "\\bin\\db2syscs.exe" | Select-Object -First 1 ).trim()
      $env:PATH        = "$script:DB2_HOME\bin;" + $env:PATH
      message_log "----- variables ------"
      message_log "DB2_HOME=$script:DB2_HOME "
      message_log "DATABASE=$script:DATABASE"
      message_log "USER=$script:USER"
      message_log "ACTION=$script:ACTION"
      message_log "ROLE=$script:ROLE"
      check_role
      switch (${ACTION} ) {
        "CREATE_USER" {
          $script:SQL = "GRANT CONNECT on database TO user $script:USER"
          execute_sql
        }
        "UNLOCK_USER"    {
          message_log "RC=1 - Fail - unlock_user not supported for db2 users"
          remove_temp_files
          exit 1
        }
        "RESET_PASSWORD" {
          message_log "RC=1 - Fail - reset_password not supported for db2 users"
          remove_temp_files
          exit 1
        }
        "REMOVE_USER"    {
          execute_remove_user
        }
        "DISABLE_USER"   {
          message_log "RC=1 - Fail - disable_user not supported for db2 users"
          remove_temp_files
          exit 1
        }
        "ADD_ROLE"       {
          $script:SQL = "GRANT  $script:ROLE  TO user $script:USER"
          execute_sql
        }
        "REMOVE_ROLE"    {
          $script:SQL = "REVOKE  $script:ROLE  FROM user $script:USER"
          execute_sql
        }
      }
      message_log "RC=0 Successfully completed"
      remove_temp_files
      exit 0
    }
  }
}
###############################################################################
# Will call main() with arguments passed on command line.
# If the script doesn't need arguments, you can safely remove "@args" and keep
# only main
main @args
