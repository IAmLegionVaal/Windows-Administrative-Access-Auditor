#requires -Version 5.1
<# Created by Dewald Pretorius. Read-only local administrative access validator. #>
[CmdletBinding()]param([ValidateRange(1,100)][int]$MaximumAdministrators=10,[string]$OutputPath=(Join-Path ([Environment]::GetFolderPath('Desktop')) 'Administrative_Access_Validation'))
$ErrorActionPreference='Stop';New-Item -ItemType Directory $OutputPath -Force|Out-Null;$s=Get-Date -Format yyyyMMdd_HHmmss
try{$members=@(Get-LocalGroupMember Administrators -ErrorAction Stop|Select-Object Name,ObjectClass,PrincipalSource,SID);$unknown=@($members|Where-Object{$_.Name -match '^S-1-' -or -not $_.PrincipalSource});[ordered]@{Generated=(Get-Date);MemberCount=$members.Count;MaximumAdministrators=$MaximumAdministrators;UnknownPrincipalCount=$unknown.Count;Members=$members;UnknownPrincipals=$unknown}|ConvertTo-Json -Depth 6|Set-Content (Join-Path $OutputPath "admin_access_$s.json");if($members.Count-gt$MaximumAdministrators-or$unknown.Count){exit 1};exit 0}catch{Write-Error $_;exit 5}
