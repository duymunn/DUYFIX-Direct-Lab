# DUYFIX Direct Lab

**LAB-001 — private research repository**, independent of [DUYFIX v2.2.1](https://github.com/duymunn/DUYFIX).

**Current state:** research documentation and read-only VAMT environment checks only. There is no activation functionality in this repo.

## Goal

Investigate officially supported Windows/Office activation methods directly involving Microsoft, without PITVN, starting with the Volume Activation Management Tool (VAMT) and its proxy activation workflow.

## Safety and isolation

- Do not change, import, or synchronize source files from the production DUYFIX repository.
- Do not commit PITVN API keys, GitHub tokens, Microsoft logins, product keys, IIDs, CIDs or customer logs. Private GitHub does not make secrets safe to commit.
- No activation, key installation, license-reset, CID request or network transmission is performed by the initial lab script.
- Use valid, authorized licenses and test machines. Never bypass Microsoft sign-in, CAPTCHA, licensing limits or unpublished APIs.

## What official Microsoft documentation establishes

VAMT proxy activation can collect product Installation IDs, submit them to Microsoft on behalf of eligible Windows/Office products, obtain Confirmation IDs and apply them. A supported VAMT installation is normally part of Windows ADK and uses an SQL database. The official VAMT PowerShell documentation specifies 32-bit Windows PowerShell (x86).

Get-VamtConfirmationId accepts VAMT product objects or a .cilx file, **not an arbitrary IID string**. Availability for any particular customer Office SKU and the UltraViewer workflow remains unverified.

## Files

- scripts/Test-VamtEnvironment.ps1 — local, read-only VAMT prerequisites check; no activation.
- docs/TEST_PLAN.md — testing plan and evidence acceptance criteria.
- .gitignore — prevents accidental commits of typical private artifacts.

## First test

Clone this private repository using GitHub authentication, open **Windows PowerShell (x86)** on your lab PC, and run:

    & '.\scripts\Test-VamtEnvironment.ps1'

On 64-bit Windows, x86 PowerShell is normally at C:\Windows\SysWOW64\WindowsPowerShell\v1.0\powershell.exe.

Do not expect unauthenticated 'irm https://raw.githubusercontent.com/...' to work with this private repo. Never put GitHub tokens in one-line commands for customer PCs.

## Official references

- https://learn.microsoft.com/en-us/windows/deployment/volume-activation/introduction-vamt
- https://learn.microsoft.com/en-us/windows/deployment/volume-activation/install-vamt
- https://learn.microsoft.com/en-us/windows/deployment/volume-activation/proxy-activation-vamt
- https://learn.microsoft.com/en-us/windows/deployment/volume-activation/use-vamt-in-windows-powershell
- https://learn.microsoft.com/en-us/powershell/module/vamt/get-vamtconfirmationid

**LAB-001 does not issue or install a CID.**