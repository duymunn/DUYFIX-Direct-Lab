# LAB-001 / LAB-002 Test Plan

## Principle

Keep `duymunn/DUYFIX` production v2.2.1 untouched. All tests use authorized, known-good licenses and disposable/test systems. The lab must never assume that a generated CID is guaranteed or that a rejection can be bypassed.

## Phase 1 — Environment readiness (current)

1. Run `scripts/Test-VamtEnvironment.ps1` locally on an authorized Windows lab PC.
2. Record whether the process is 32-bit Windows PowerShell, elevated, and whether Windows ADK/VAMT is installed.
3. Check whether a local or remote SQL Server will be available for VAMT, without changing service settings.
4. Review the output manually. **Do not paste customer details, keys, raw IIDs or CIDs into GitHub.**

Acceptance: script is read-only and finishes without contacting Microsoft or modifying a license. Code review passes; machine execution remains unverified until user runs it.

## Phase 2 — Official VAMT setup (not implemented)

1. Install Microsoft Windows ADK VAMT on a separate management PC, following Microsoft's own documentation.
2. Configure a supported SQL database for VAMT. Observe Microsoft documentation that VAMT PowerShell uses Windows PowerShell (x86).
3. Check that Microsoft VAMT cmdlets are available (`Get-Command -Module VAMT` after properly importing the module).
4. Add a **test-only** device using authorized administrative/WMI access and validate that its product is eligible for proxy activation.

Acceptance: VAMT sees an authorized test product and reports its licensing state; all operations are documented before any activation request.

## Phase 3 — Controlled CID test (future; needs explicit agreement)

1. Confirm license type, key provenance, and right to activate.
2. Read Microsoft's VAMT documentation for supported `Get-VamtConfirmationId -Products ...` or `-FileName ...` input. Do not treat a bare IID as supported API input.
3. Compare a Windows Retail case and an Office case **only where VAMT explicitly supports the product**.
4. Collect only redacted outcome metadata (e.g., successful/not successful, product family, key channel, failure code, stage). Do not store raw identifiers.
5. Assess whether the workflow can operate via remote management or offline `.cilx` transfer without exposing customer credentials.

Acceptance: Microsoft-issued CID for an authorized test product and verified `Licensed` status, with all prerequisites and limits documented. No claim of success until performed.

## Decisions before implementation

- Can the management PC be permanently configured with Windows ADK/VAMT + SQL, or is a portable solution mandatory?
- Are customer computers on the same network, VPN, or UltraViewer only? VAMT documentation expects remote administration/WMI access, which UltraViewer does not automatically provide.
- Which actual product SKUs and channels must be supported? Test each separately.
- How should the app switch between online activation, VAMT-assisted proxy activation, and official manual activation?

## Security

Do not automate Microsoft account sign-in, bypass CAPTCHA, reverse engineer private activation protocols, share customers' license secrets, or copy the PITVN credential into this repository.

## Official Microsoft documentation

- https://learn.microsoft.com/en-us/windows/deployment/volume-activation/proxy-activation-vamt
- https://learn.microsoft.com/en-us/windows/deployment/volume-activation/install-vamt
- https://learn.microsoft.com/en-us/windows/deployment/volume-activation/use-vamt-in-windows-powershell
- https://learn.microsoft.com/en-us/powershell/module/vamt/get-vamtconfirmationid