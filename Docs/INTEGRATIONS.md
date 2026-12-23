# Third-party integrations

Bifrost Server Manager uses external services as part of game installation and administration. The available integrations depend on the published build, the user's permissions, and the selected Host policy.

## SteamCMD downloads

A reviewed Blueprint defines a dedicated-server application ID and runtime requirements. When an operator starts an installation or supported update, the Host uses SteamCMD to request the game files from Steam. The Steam application determines whether anonymous downloads are available or an authorized account with the appropriate entitlement is required. This repository distributes Bifrost software and deployment metadata. Game binaries are obtained from their respective providers.

## Steam Workshop metadata

An authorized panel operator can look up a Workshop item by its published file ID. Bifrost sends that ID to Steam's published-file details endpoint and displays the returned public listing information, such as the title, description, and preview link. The lookup request contains the selected item ID. Steam account credentials, Bifrost license keys, and server files are outside the lookup request.

Adding eligible content to a server is a separate administrator action that follows the selected game and Host policy. The game runtime controls content downloads and visibility. Restricted or unavailable items can fail to resolve.

## Release and access requirements

Use the current published build and review the [supported release scope](../Docs/Supported-Release-Scope.md) for the exact game and platform. Third-party integrations operate under the provider's terms and applicable access requirements. This documentation describes Bifrost behavior and makes no claim of provider affiliation or API approval.

[Project overview](../README.md) · [Operator guide](../docs/USER_GUIDE.md)
