[![Quranum Protocol — RON and TIA token contracts on BNB Smart Chain](assets/banner.svg)](https://app.qura.finance/)

<p align="center">
  <a href="https://app.qura.finance/"><strong>Open app ↗</strong></a> &nbsp; · &nbsp;
  <a href="#tokens">Tokens</a> &nbsp; · &nbsp;
  <a href="#mainnet">Mainnet</a> &nbsp; · &nbsp;
  <a href="#contracts">Contracts</a> &nbsp; · &nbsp;
  <a href="#security-review">Security review</a>
</p>

## Tokens

[Quranum Protocol](https://app.qura.finance/) connects productive assets with onchain capital markets. RON and TIA serve distinct roles in the protocol and share a common system for managing token permissions.

<table>
<tr>
<td width="50%" valign="top">
<img src="assets/token_ron.svg" width="44" alt="RON" />
<h3>RON · Governance</h3>
<p>RON is the protocol’s governance and value capture token. The RON contract tracks balances and lets authorized issuers mint tokens.</p>
</td>
<td width="50%" valign="top">
<img src="assets/token_tia.svg" width="44" alt="TIA" />
<h3>TIA · Community incentives</h3>
<p>TIA supports community incentives. The TIA contract tracks lifetime issuance and recorded burns separately. Burning TIA does not restore minting capacity.</p>
</td>
</tr>
</table>

## Mainnet

**BNB Smart Chain** &nbsp; · &nbsp; Chain ID `56` &nbsp; · &nbsp; ERC-20

Select an address to inspect the deployed contract on BscScan.

| Token | Decimals | Contract address |
| :--- | :---: | :--- |
| RON | 6 | [`0x4064D19eFD149F4c7E9c62441cbE43F80Ab34A5C`](https://bscscan.com/address/0x4064D19eFD149F4c7E9c62441cbE43F80Ab34A5C#code) |
| TIA | 6 | [`0xb8Ec395dDc661D175498bdAd624dfC45447D848B`](https://bscscan.com/address/0xb8Ec395dDc661D175498bdAd624dfC45447D848B#code) |

## Contracts

Both tokens use the same authority. It checks permissions separately for each token, so an account can have minting rights for RON without having them for TIA.

| Solidity source | Responsibility |
| :--- | :--- |
| [`QuranTokens.sol`](contracts/quran/QuranTokens.sol) | Defines `RONToken` and `TIAToken`, including issuance and TIA burn accounting. |
| [`QuranTokenAccess.sol`](contracts/quran/QuranTokenAccess.sol) | Passes the token address, requested role and account to the shared authority for each permission check. |
| [`QuranAuthority.sol`](contracts/quran/QuranAuthority.sol) | Manages permissions and two-step administrator transfers. |

This repository covers the token contracts and their access controls. Governance voting and reward distribution are outside its scope.

## Security review

The Qura Finance team has acknowledged all findings from CertiK’s review of the RON and TIA token contracts and their access controls.

To report a vulnerability privately, follow the [security policy](SECURITY.md).

## Usage restrictions

**All rights reserved.** This repository is public for inspection, verification and security review only. This publication grants no permission to reuse, modify, redistribute or deploy the code, or to use the documentation or brand assets, for commercial or noncommercial purposes. See the [full terms](LICENSE).

---

<p align="center"><a href="https://app.qura.finance/">app.qura.finance ↗</a> &nbsp; · &nbsp; <a href="https://github.com/Quranum-Protocol/qura-security/tree/main/contracts/quran">Browse source</a></p>
