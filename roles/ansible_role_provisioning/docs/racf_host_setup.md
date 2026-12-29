# RACF Host Setup Guide

## Synopsis

This document explains the prerequisites for setting a RACF Mainframe environment/host to be used with the [UAT Provisioning Playbook](../../../README.md)

<br>

## Automation User Creation/Configuration

1 - Request the creation of the user used in the automation with the standard xxxIPAT1 username in the environment in question.

2 - Request the creation of the group that will receive the access that the automation user will use in the environment in question.

3 - Configure the customer environment in UAT.

4 - Check whether the SSH connection is active in the environment. If it is not active, request activation from the z/OS support team.

5 - Create a public/private key pair and set the public key to the `/u/<xxxPAT1>/.ssh/authorized_keys` file in the environment in question. The private key must be set by the account team on the account jumpserver(s).

6 - Set up a variable named `parmlib` n the AS Inventory. This variable will define the parameter file name for the account, if it is not set, it will default to the automation user username (`<xxxPAT1>`)

Below are the commands to create/configure the automation user and group. Replace the values between <> with the actual values:

The group for the automation user must be created as

`ADDGROUP GKYNUAT OWNER(<superior-group-default>) SUPGROUP(<superior-group-default>) DATA('UAT Request: <UAT request number> – UAT Access Commands') OMVS(AUTOGID)`

The user must be created as

`ADDUSER <xxxIPAT1> NAME('ZOS UAT AUTOMATION') DATA('ZOS UAT AUTOMATION') SPECIAL DFLTGRP(<dfltgrp>) OMVS(AUTOUID) HOME(<home-default>) PROGRAM(<program-default>)) NOPASSWORD WORKATTR( WAACCNT('BR/S/<intermediate code>/KYNDRYL/<role>')WAROOM(<dataset-parmlib>))`

User connection to the group:

`CONNECT <xxxIPAT1> GROUP(GKYNUAT) OW(GKYNUAT)`

Profile definition in the DATASET class:

`ADDSD ‘<xxxIPAT1.**>’ GEN UACC(N) OW(<xxxIPAT1>)`

Alias definition:

`DEF ALIAS (NAME('<xxxIPAT1>') RELATE('<master-catalog>')) CAT('<user-catalog>')`

Group permissions:

`PERMIT BPX.SUPERUSER CLASS(FACILITY) ID(GKYNUAT) ACC(R)`

(access required to grant “SU” when creating directories in the user creation process)

`PERMIT ‘<master-catalog>’ GEN ID(GKYNUAT) ACC(U)`

(access required to set the user alias in the catalog during the user creation process)

## Parameters File Creation

Create a partitioned DATASET (PDS) named `filename`.PARMLIB, where `filename` is the same string set up in the AS Inventory as the `parmlib` variable content, with the following members and content. These contents serve as a reference for the automation user to maintain the standards of the environment in question and are applied to users managed via UAT Automation, not to the automation user itself:

Member CONFIG:
Must contain:

- DFLTGRP and OMVSGRP parameters specifying the DEFAULT GROUP used in the environment.
- The HOME and PROGRAM parameters, which specify the pattern of directories to be used in the OMVS segment during user creation.
- Parameters for specifying the location of the LABEL field
- DELUSER parameter specifying whether the automation should perform the deletion in the environment

Sample:

```text
DFLTGRP= KYNUSER
HOME= /u/{userid}
PROGRAM= /bin/sh
LABEL= DATA ('{label}')
OMVSGRP= KYNUSER
DELUSER= NO
```

Member TSO:
Must contain the parameters used in the user TSO segment. Sample:

```text
ACCTNUM= P01L
HOLDCLASS= H
JOBCLASS= A
MSGCLASS= p
PROC= IKJACCNT
SIZE= 500000
SYSOUTCLASS= H
UNIT= SYSALLDA
```
