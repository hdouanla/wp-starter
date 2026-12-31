# wp-starter

A ready-to-use WordPress starting point for [LocalWP](https://localwp.com), by **RepOtz**.

> **Mac**: tested. **Windows and Linux**: not tested yet. If a step fails, [let us know](https://github.com/hdouanla/wp-starter/issues), with your system and the message you see.

You install the starter **only once** on your computer. You then turn it into a template, which LocalWP calls a **blueprint**. Every new client site starts from that template, with the plugins and settings already in place.

| I want to… | Go to |
|---|---|
| Install the starter for the first time | [1. Install the starter](#1-install-the-starter-only-once) |
| Create a site for a client | [2. Create a client site](#2-create-a-client-site) |
| Put a client site online | [3. Before going live](#3-before-going-live) |
| Move to a new version of the starter | [Updates](#updates) |
| Fix a problem | [Help and troubleshooting](HELP.md) |

**The installed site is in Canadian French.** This guide gives the WordPress menu names in English, with the French label in parentheses. The script messages are also in French.

## 1. Install the starter (only once)

No commands to type: everything happens in LocalWP and WordPress.

### Before you start

- [ ] [LocalWP](https://localwp.com) installed.
- [ ] The **`wp-starter-….zip`** package, downloaded from the [**Releases**](https://github.com/hdouanla/wp-starter/releases/latest) section of this GitHub page (right-hand column). Do not take "Source code".
- [ ] The **Elementor Pro** zip (paid), downloaded from [your Elementor account](https://my.elementor.com/subscriptions/), and its license.

Do not unzip the files. On a Mac, Safari may do it by itself: if so, uncheck Safari → Settings → General → "Open 'safe' files after downloading", then download them again.

### Step 1: import the package

1. Drag `wp-starter-….zip` into the LocalWP window.
2. Name the site exactly **`wp-starter`**, keep the suggested settings and finish the import.

### Step 2: add Elementor Pro

The package already includes **Elementor**, the free version. **Elementor Pro** is added on top of it: keep both.

1. In LocalWP, start the site, then click ***WP Admin***. You are logged in as `repotzadmin`, without a password.
2. **Plugins → Add Plugin → Upload Plugin** (*Extensions → Ajouter → Téléverser une extension*): choose the Elementor Pro zip, install it and activate it.
3. **Elementor → License** (*Licence*): activate your license.

### Step 3: save the template

In LocalWP, open the menu of the `wp-starter` site (⋯ or right-click) → ***Save as Blueprint*** → name: `wp-starter`, followed by the version number of the package.

**The starter is ready.** Keep the `wp-starter` site and its folder: they are used to create client sites.

## 2. Create a client site

### Step 1: create the site

In LocalWP: *Create a new site* → *Create from a Blueprint* → choose `wp-starter` → give the site a name.

### Step 2: personalize it

**On Windows, only once:** install [Git for Windows](https://git-scm.com/downloads/win) in the suggested folder, restart LocalWP, then choose **Git Bash** as the terminal in its preferences. The command works neither in Command Prompt nor in PowerShell.

In LocalWP, click ***Open site shell*** on the **new** site (not on `wp-starter`). A terminal opens: paste this command into it, with the client's name and email:

```bash
bash ~/Local\ Sites/wp-starter/starter/scripts/new-site.sh --name "Client name" --email contact@client.com
```

The script renews the security keys and shows a **password** for `repotzadmin`, unique to this site. **Write it down right away: it is shown only once.**

### Step 3: reactivate Elementor Pro

In wp-admin, the ***License mismatch*** message is normal: the copied license is tied to the starter's address. Click the button in that message, or go to **Elementor → License** (*Licence*).

Do not do this on a simple test site: the license may limit the number of sites.

### Step 4: build the site

- **Languages**: run the Polylang setup wizard if the site is bilingual.
- **SEO**: complete the Yoast first-time configuration. Its warning about blocked robots is normal until the site goes live.
- **Structured data**: fill in `config/snippets/hfcm-jsonld-organisation.html`, then paste the result into HFCM.
- **Designs**: build them with Novamira.

## 3. Before going live

Once testing is finished:

1. **Allow search engines**: Settings → Reading (*Réglages → Lecture*), uncheck the box that asks search engines not to index the site.
2. **Hide the login page** with WPS Hide Login, already installed but inactive so that it does not get in the way of testing:
   - Plugins (*Extensions*) → activate **WPS Hide Login**.
   - Settings → General (*Réglages → Général*), at the very bottom: replace `login` with an address unique to this client and hard to guess, then save.
   - Write this address down and give it to the client.
   - Try it in a private window **before** logging out. The old address then leads to a 404 page: this is intended.
3. **Check the Elementor Pro license** after moving to the final address: reactivate it if *License mismatch* comes back.

## Updates

**Do not update the `wp-starter` site yourself.** RepOtz checks the new versions, then publishes a new package. If wp-admin announces updates on this site, that is normal.

To move to a new version of the starter:

1. Delete the `wp-starter` site in LocalWP.
2. Repeat [part 1](#1-install-the-starter-only-once) with the new package and an up-to-date Elementor Pro zip.
3. Test a site created with the new blueprint, then delete the old blueprint.

**Your client sites do not change.** They are updated separately, like any WordPress site.

## Need help?

- **An error message, a 404 page, a lost password**: see [`HELP.md`](HELP.md).
- **The exact contents of the starter, and the scripts**: see [`HELP.md`](HELP.md#reference).
- **Suggesting a fix or maintaining the starter**: see [`MAINTENANCE.md`](MAINTENANCE.md).
