<!--
SPDX-FileCopyrightText: 2026 Euro-Office contributors
SPDX-License-Identifier: AGPL-3.0-only
-->

# Euro-Office

**Your sovereign office**

![Euro-Office Document](https://raw.githubusercontent.com/Euro-Office/.github/refs/heads/main/screenshots/screenshot.png)

## What is Euro-Office?

Euro-Office provides a truly open, transparent, and sovereign solution for collaborative document editing.

Euro-Office is not designed for stand-alone use, but developed to be a web based and integrated in another product that handles documents, for example a file sharing solution, an online wiki, a project management tool and so on.

### Key features

With Euro-Office you can view, edit and work with others on spreadsheets, documents, presentations and even PDF files. It has a nice web interface and we are also working on mobile and desktop apps.

* Work with DOCX, PPTX, XLSX, PDF, ODT, ODS, ODP, TXT and many other file formats
* Edit documents, spreadsheets and presentation files with others in real time
* Save the document back to the application you used to open it or download in various file formats

## Install

Euro-Office is available in two builds made from the same source:

* **Nextcloud Office**: signed builds for production use, with package repositories and professional support through a [Nextcloud Enterprise subscription](https://nextcloud.com/enterprise/)
* **Euro-Office**: unsigned community builds for testing and contributing

| | Nextcloud Office | Euro-Office |
|---|---|---|
| Desktop Editors (Windows, macOS, Linux) | [Download](https://github.com/nextcloud-releases/Office-DesktopEditors/releases/latest) | [Download](https://github.com/Euro-Office/DesktopEditors/releases/latest) |
| Document Server (deb, rpm, Docker) | [Download](https://github.com/nextcloud-releases/Office-DocumentServer/releases) | [Download](https://github.com/Euro-Office/DocumentServer/releases/latest) |

The Document Server is not a standalone application and needs a platform such as Nextcloud that stores the files. See the [installation guide](https://euro-office.github.io/documentation/installation/) for package repositories and step-by-step instructions.

## Documentation

The official documentation is available at [euro-office.github.io/documentation](https://euro-office.github.io/documentation/).

## About the community

Euro-Office is open source and developed in public by a community of individuals and organizations. We welcome contributions from anyone, including individuals, companies, public organizations and non-profits. We encourage anyone who cares about free and open source, modern office technology to get involved! Our goal is to have as few barriers as possible to contribution.

Current contributors and supporters include:

* Abilian
* BTactic
* EuroStack
* IONOS
* Nextcloud
* Office.EU
* Open-Xchange
* OpenProject
* Soverin
* Tuta
* XWiki
* **Want to see your organization here?** We welcome new contributors and supporters! Reach out to us.

### Euro-Office liberates the ONLYOFFICE code base

Euro-Office is based on the original ONLYOFFICE software developed by Ascensio System SIA, licensed under AGPL-3.0-only with additional terms (see each repository's `LICENSE`). This code base is being extensively reviewed and cleaned up, with the goal of making it easy to build and contribute to.
Why did we resort to a fork, rather than collaborate? Of course, forking should be a last resort. Unfortunately, open collaboration with ONLYOFFICE was not possible, for a number of reasons:
* Contributing is impossible or greatly discouraged. ONLYOFFICE typically does not review or accept pull requests. Build instructions are unreliable, outdated or just plain broken.
* The company regularly makes controversial decisions like closing off features in the mobile apps like mobile editing, and the removal of an administrator panel.
* Lacking transparency. Commit messages, when visible, often just refer to an issue number in an internal issue tracker. There are quite a number of binary blobs and compiled or obfuscated code blobs. Most internal code comments are Russian which makes is hard to work with.
* The mobile apps are not really open source but just wrappers. Example. The apps have extensive proprietary sections which will need to be re-implemented. Work on this is underway.
* ONLYOFFICE is a Russian company (despite many attempts to hide this), and nearly all developers reside in Russia. Open Source is a global effort, but current political situation makes collaboration hard and trust difficult to earn. Especially when development is not transparent and open. A lot of users and customers require software that is not potentially influenced or controlled by the Russian government.

### Code of conduct
See our [Code of Conduct here.](https://github.com/Euro-Office/.github/blob/main/CODE_OF_CONDUCT.md)

## Get involved
Get involved! You can file issues, propose pull requests and more. We are looking forward to make the digital sovereign office space better than ever before!

Check the [DocumentServer repository](https://github.com/Euro-Office/DocumentServer) on how to get started running and contributing to Euro-Office and see the [CONTRIBUTING.md](https://github.com/Euro-Office/DocumentServer/blob/main/README.md) there for information on the process.

### Governance

We are in the process of setting up a transparent governance structure with a steering committee. In the mean time, we will follow the open source 'who codes, decides' model.

* decisions are to be made by consensus by all members (based on full agreement and agree-to-disagree)
* members are the members of the github project
* regular contributors get added to the github project based on consensus of the existing members
* these rules can be changed by a majority vote

## Getting involved

We welcome contributions from anyone. You do not need to be a project member to participate, as long as you follow the Code of Conduct.

### Individuals

* You can contribute by:
  * Reporting bugs
  * Suggesting features
  * Submitting pull requests (PRs)
    - For the process, see Contribution Process

### Organizations

Organizations can let employees contribute as individuals, or the organization itself contribute in a more structured way:

* Reach out to the project maintainers to coordinate. Contact us at euro-office-team on the proton.me mail server.
* Share:
  * Who will be working on the project
  * Which roadmap items or issues you want to take on
  * Any new proposals you plan to introduce
* We will:
  * Provide feedback where needed
  * Align on scope and direction (to avoid conflicts)
  * And when agreed, add your organization to the list of supporters
    - (for how we decide, see Governance)

### Project membership

You become a project member if:

* You contribute consistently and significantly over time, think 3-6 PR's merged over a few months, and
* Existing project members agree to add you

Alternatively:

* If your employer formally joins the project, designated contributors may be added as members.

### Collaboration principles

* The project is open by default
* Contributions are guided by:
  * Constructive discussion
  * Rough consensus
  * Code quality and maintainability

### Learn more about Open Source

If you are new to open source, these resources are useful:

* https://opensource.guide/
* https://opensource.guide/how-to-contribute/
* https://www.firsttimersonly.com/
* https://docs.github.com/en/get-started/quickstart/contributing-to-projects

## FAQ
* What is Euro-Office?
    * An online office component for real-time collaborative editing of Office documents like DOCX, PPTX, XLSX as well as the ODF file formats ODS, ODT and ODP.
    * It can be embedded in digital workplace or online productivity solutions like XWiki, OpenProject, Nextcloud Hub and others to edit documents.
* How does Euro-Office compare to IONOS Workspace, office.eu, Nextcloud Hub or XWiki:
    * Euro-Office is a code name for the code we work on here. It is an integration component, not a stand-alone product, which merely handles document editing itself. Storage, as well as navigation, permissions and sharing logic has to be offered by a platform it is integrated in, like Nextcloud Office or OpenProject.
* Who started Euro-Office?
    * Euro-Office is an initiative of a group of European companies who saw a need for a real open, sovereign online office suite that works well with the proprietary file formats of Microsoft. Initial contributors and supporters include IONOS, Nextcloud, Eurostack, XWiki, OpenProject, Abilian, BTactic and others.
* Why was a new office suite needed
	* We saw a need for a more modern suite with a great MS compatibility and excellent desktop and mobile applications.
* Why did you not work with libreoffice and collabora online?
	* We believe open source is about collaboration and we look for opportunities for integration and collaboration with the LibreOffice community and companies like Collabora. There are already some ideas how to collaborate for example in the document converter.
* Can I buy support or a subscription for Euro-Office?
	* Not at the moment, but in the future some of the contributing companies might offer support subscriptions
* Is Euro-Office just for Europeans? Isn't open source without borders?
    * Open Source is an international movement, and we are definitely open to contributions by anyone, anywhere! All code will be judged on its merits, not on its origin, and receive equal review. And, of course, anyone is welcome to use Euro-Office in line with the license of each repository, see its `LICENSE` file!
* Can I name my project Euro-Office (something), or say "we ship Euro-Office"?
    * Euro-Office is "just the code", not a product or thing in itself. To avoid confusion about that and the origins/relations with other projects, we don't want others to use it like it IS an office suite you can just run or integrate. This also keeps us from getting all complaints about any use of our code base! So no, you should use your own name, and not put Euro-Office in a name, a website domain, or similar. 
	* For example, if you use Nextcloud Office in Nextcloud - yes, it is built on code from the Euro-Office project, but it is Nextcloud Office. Nextcloud maintains it and ensures it works well, the Euro-Office project does not. If you have issues with Nextcloud Office, report them to Nextcloud, not here. The same goes for other products using our code: anything outside of this GitHub repo was not created by us and thus should not be considered "Euro-Office".
	* Of course we appreciate credit where it is due, but keep this to a minimal mention in an about dialog.
