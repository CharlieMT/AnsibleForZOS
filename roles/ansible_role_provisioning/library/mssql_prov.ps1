#!powershell

#Requires -Module Ansible.ModuleUtils.Legacy

$ErrorActionPreference = "Stop"

$params = Parse-Args $args -supports_check_mode $false
$action = Get-AnsibleParam -obj $params -name "action" -type "str"  -failifempty $true -validateset "create_user","remove_user","enable_user","disable_user","unlock_user","add_role","remove_role","reset_password"
$server = Get-AnsibleParam $params "server" -type "str" -default 'localhost'
$user = Get-AnsibleParam -obj $params -name "user" -type "str"  -failifempty $true
$password = Get-AnsibleParam -obj $params -name "password" -type "str"
$role = Get-AnsibleParam -obj $params -name "role" -type "str"
$queryLog = ""

$result = @{
    changed = $false
}

$no_validation_actions = @("remove_user","enable_user","disable_user")
$role_input = @("add_role","remove_role")
$password_input = @("create_user","unlock_user","reset_password")
function ValidateInputs {
#Function to validate module inputs

    if (($action -in $role_input -and $role.Length -gt 0) -or ($action -in $password_input -and $password.Length -gt 0 )){
        OpenConnection
    }
    else {
        $result.failed = $true
        if ($action -in $password_input){
            $result.msg = "Action: $($action) requires password: option to be filled"
        } elseif ($action -in $role_input) {
            $result.msg = "Action: $($action) requires role: option to be filled"
        }
    }
}

$hashActions = @{
    standard = "BEGIN TRY
                    standard_sql_command
                    PRINT 'OK - Command executed successfully'
                END TRY
                BEGIN CATCH
                    DECLARE @errormessage VARCHAR(2048);
                    SELECT @errormessage = ERROR_MESSAGE();
                    PRINT 'NO ACTION - ' + @errormessage
                END CATCH"
    create_user = "CREATE LOGIN ["+$user+"] WITH PASSWORD = N'"+$password+"', DEFAULT_DATABASE=[master], CHECK_EXPIRATION=OFF, CHECK_POLICY=OFF"
    remove_user = "DROP LOGIN ["+$user+"]"
    enable_user = "ALTER LOGIN ["+$user+"] ENABLE"
    disable_user = "ALTER LOGIN ["+$user+"] DISABLE"
    unlock_user = "ALTER LOGIN ["+$user+"] with PASSWORD=N'"+$password+"' UNLOCK"
    reset_password = "ALTER LOGIN ["+$user+"] with PASSWORD=N'"+$password+"'"
    add_role = "EXEC master..sp_addsrvrolemember @loginame = N'"+$user+"', @rolename = N'"+$role+"'"
    remove_role = "EXEC master..sp_dropsrvrolemember @loginame = N'"+$user+"', @rolename = N'"+$role+"'"
}

function OpenConnection {
#Function to open connection to SQL Server, listen and retrieve the result from the SQL query
    try {
        $sqlConn = New-Object System.Data.SqlClient.SqlConnection
        $sqlConn.ConnectionString = "Server=$server;Integrated Security=true;Initial Catalog=master"
        #Handler needed to listen and retrieve the result from the SQL query
        $handler = [System.Data.SqlClient.SqlInfoMessageEventHandler] {
            param($sqlSsender, $sqlEvent)
            $queryLog = $sqlEvent.Message
            $result.ansible_module_results = "$($queryLog)"
            Write-Output $sqlSsender
        };
        $sqlConn.add_InfoMessage($handler);
        $sqlConn.FireInfoMessageEventOnUserErrors = $true
        $sqlConn.Open()
        ExecuteAction
     }
     catch {
        $result.failed = $true
        $result.msg = "Failed to connect to SQL server: $($_.Exception.Message)"
     }
}
function ExecuteAction {
#Function to execute the provisioning action
    try {
        $SQLCommand = New-Object System.Data.SqlClient.SqlCommand
        $SQLCommand.CommandText = $hashActions['standard'].replace('standard_sql_command',$hashActions[$action])
        $SQLCommand.Connection = $sqlConn
        $SQLCommand.ExecuteReader()
        if ($result.ansible_module_results  | Where-Object { $_.Contains("OK -") }){
            $result.changed = $true
        }
        else{
            $result.changed = $false
        }
        $result.msg = "The action $($action) was executed successfull for user $user"
        $sqlConn.Close()
     }
     catch {
        $result.failed = $true
        $result.msg = "Failed to execute action: $($_.Exception.Message)"
        $sqlConn.Close()
     }
}

if ($action -in $no_validation_actions){
    OpenConnection
}
else{
    ValidateInputs
}

Exit-Json $result