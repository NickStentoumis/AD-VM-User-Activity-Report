# Active Directory VM User Activity Monitor

PowerShell script for tracking user logon activity on virtual machines by querying Active Directory and Windows Event Viewer security logs.

## Overview

This script retrieves virtual machine information from Active Directory and correlates it with Windows Security Event logs to provide a comprehensive view of:
- Last user logon on each VM
- Last logon timestamps from AD attributes
- Recent user activity from Event Viewer security logs

## Use Cases

- **VDI Environment Monitoring** - Track user activity across Virtual Desktop Infrastructure
- **Compliance Reporting** - Generate user access reports for audit purposes
- **Resource Optimization** - Identify unused or underutilized VMs
- **Security Auditing** - Monitor privileged logon activity on virtual machines
- **Capacity Planning** - Understand VM usage patterns

## Prerequisites

### Required Modules
```powershell
# Active Directory module
Import-Module ActiveDirectory

# No additional modules needed for Event Viewer queries