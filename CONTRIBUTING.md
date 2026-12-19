<!--
  - SPDX-FileCopyrightText: 2026 Euro-Office contributors
  - SPDX-License-Identifier: AGPL-3.0-only
-->

# Contributing to Euro-Office

Thanks for wanting to contribute to Euro-Office. That's great!

Euro-Office is open source and developed in public. We welcome contributions from anyone - individuals, companies, public organizations and non-profits - as long as you follow our [Code of Conduct](CODE_OF_CONDUCT.md).

This file is the organization-wide default. The full contribution process - design rules, coding guidelines and the issue-first workflow - is documented in the [DocumentServer Contribution Guidelines][devprocess]. Triage, review and merge rules are in [MAINTAINING.md](MAINTAINING.md). Individual repositories may add their own `CONTRIBUTING.md` with component-specific details.

## Licensing and sign-off

Each repository's license is in its `LICENSE` file. Most are [AGPL-3.0-only][agpl], and some of those add ONLYOFFICE's additional terms under Section 7; a few are Apache-2.0 or LGPL-3.0. Contributions must be compatible with the license of the repository you contribute to.

Commits are required to be signed off. By adding a `Signed-off-by` trailer (`git commit -s`) you certify the [Developer Certificate of Origin][dco] - that you wrote the contribution or otherwise have the right to submit it under the project's license.

### License headers

Euro-Office is based on ONLYOFFICE, so many files carry upstream copyright headers.

* **Existing, copied or derived files:** keep upstream attribution, dates, licenses, additional terms and modification notices as they are. Do not replace or rewrite upstream notices, and do not bump years just because you touched a file.
* **New files:** add our notice as SPDX headers, for example:

  ```
  SPDX-FileCopyrightText: 2026 Euro-Office contributors
  SPDX-License-Identifier: <the repository's license identifier>
  ```

## AI-assisted contributions

Euro-Office allows contributions made with the help of AI tools. You are the author of everything you submit - AI assistance does not change that responsibility.

* **Disclosure:** Declare AI tool use in the PR description and add an `Assisted-by: AGENT_NAME:MODEL_VERSION` git trailer to each affected commit.

* **Accountability:** You must be able to explain, defend, and modify every line you submit. If a reviewer asks why something works a certain way, "the AI wrote it" is not an answer.

* **Communication:** PR descriptions, comments, and issue reports may be AI-drafted, but must be written for human readers, short and concise, with every claim verified by you. This applies throughout the review process - passing reviewer feedback to an AI and posting whatever comes out without review is not acceptable.

* **Quality:** AI output must be quality assured by the human, i.e. reviewed, cleaned up, and tested before submission. New features must be tested on a live instance by you, not by an agent. Code that has never been executed, or that shifts debugging work onto maintainers, will not be accepted.

* **Licensing:** Ensure AI-generated code contains no material incompatible with the license of the repository you are contributing to.

For the full policy including autonomous agent rules, security reports, and beginner issues, read the [AI Contribution Policy][aipolicy].

## Pull request requirements

Reviewers check these first. A PR that misses one stays in draft or gets sent back before a detailed review.

* **Linked issue** for anything beyond a small fix (`Fixes #123`). Larger changes are discussed in the issue before coding.
* **Focused:** one change per PR, no unrelated edits or drive-by refactors. Split big changes into steps.
* **Description:** the problem or cause in 1-2 sentences, what changed, how it was tested. Keep it to about one screen and up to date with the latest state.
* **Proof it works:** say how you ran it. Frontend changes include before and after screenshots, or a short recording for interactions.
* **Tests:** a regression test for every bug fix, a test for every feature. Untestable changes (CI config, docs) say why in the description, and a reviewer sets the `no-tests-needed` label so the `require-tests` check passes.
* **CI green**, or each failure explained as unrelated.
* **Hygiene:** conventional commit messages and PR title, every commit signed off, licence headers on new files, AI disclosure and `Assisted-by` trailers where AI helped.
* **Ready for review** only when all of the above hold. Use draft PRs until then.

The [pull request template](.github/pull_request_template.md) walks you through it.

## Triage and review

How we triage issues and review pull requests, with or without agents: [MAINTAINING.md](MAINTAINING.md).

[devprocess]: https://github.com/Euro-Office/DocumentServer/blob/main/CONTRIBUTING.md
[agpl]: https://www.gnu.org/licenses/agpl-3.0.en.html
[dco]: https://developercertificate.org/
[aipolicy]: https://github.com/Euro-Office/.github/blob/main/AI_POLICY.md
