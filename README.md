# Plic for Claude

Ask Claude about your email, and have it write drafts and tidy your inbox. It works through [Plic](https://plic.vpolabs.com), a private email app for the Mac. You choose which addresses Claude may use, and only your click in Plic sends a message.

Plic is close to public beta. This plugin is the link between Claude and Plic: it needs the app, and does nothing without it.

## Set it up

You need a Mac with Apple silicon and macOS 15 or later.

1. **Get Plic** from [plic.vpolabs.com](https://plic.vpolabs.com). For now it installs through Apple's TestFlight app. Open Plic, choose "Continue Without an Account" and add an email address: Gmail, Outlook, iCloud, or any other with IMAP.
2. **Let AI apps in.** In Plic, open Settings › Agents and turn on "Let AI apps on this Mac use Plic".
3. **Install the plugin.** In Claude Code, type:

   ```
   /plugin install plic --marketplace c-Viorel/plic-for-claude
   ```

   Then start a new session. This needs Claude Code 2.1.275 or later.
4. **Ask:** "What came in today that needs an answer from me?" Plic shows a sheet saying that Claude Code wants to use your mail. Pick the addresses and what it may do, then click Allow.

**Cowork**, in Claude's app: on [your plugins page](https://claude.ai/customize/plugins/yours), choose Add › Add marketplace, paste this repository's address and install Plic. It works while Cowork runs on your Mac. If you already clicked "Add to Claude" in Plic, Cowork has Plic: skip this.

**Claude's chat** doesn't load a plugin's local tools. Click "Add to Claude" in Plic's Settings › Agents instead.

## Things to ask

- "Find the lease renewal conversation with Harper and tell me what we agreed."
- "Which bills are due, and how much is each?"
- "Draft a reply to Daniel saying Saturday at ten works. I'll read it in Plic before it goes."
- "Archive the newsletters I've already read this week."
- "Snooze the invoice from Brightwater Utilities until Monday morning."

The first two need "Read and search", the third "Also write drafts", the last two "Also organize". Change the level, or take access back, in Settings › Agents, under "Apps". After you raise it, start a new session.

## What Claude can't do

It can't send: Plic shows you the message, and you click Send. It can't delete mail, move it to Trash or Spam, make rules or folders, unsubscribe you, or get the file of an attachment. It can change only the drafts it wrote. What it organizes can be undone in Settings › Agents › Activity.

## Where your mail goes

What Claude reads goes from Plic to Claude on your Mac, and from there to Anthropic, under the terms of your Claude account. It never passes through VPO Labs, which makes Plic.

Sign-in codes, sign-in links, and card, account and ID numbers are hidden before the text leaves Plic, unless you allow them for Claude in Settings › Agents. More in the [privacy policy](https://plic.vpolabs.com/privacy/).

The plugin is one short script, `server/plic-mcp.sh`. It finds Plic on your Mac and starts the helper inside the app, which talks only to the open Plic. It uses no network, installs nothing, and reads or writes none of your files.

## If something doesn't work

**"Plic isn't installed on this Mac."** Do step 1 and step 2, then start a new session.

**"The Plic on this Mac is too old to work with AI apps."** Update Plic, then start a new session.

**"Plic isn't open on this Mac, or AI apps aren't allowed to use it."** Open Plic, do step 2, and ask again. Plic never opens by itself.

**Claude says you didn't allow it, or that it can't draft or organize.** Change what it may do in Settings › Agents, under "Apps", then start a new session.

**You quit or updated Plic while Claude was working.** Start a new session, so Claude looks your mail up again.

**Every tool appears twice.** You had already added Plic to Claude Code by hand. Keep only one of the two. To keep the plugin, run this in Terminal, then start a new session:

```
claude mcp remove --scope user plic
```

Anything else: [write to us](https://plic.vpolabs.com/contact/).

Codex, Cursor, VS Code and other AI apps don't need this plugin. In Plic's Settings › Agents, click "Copy Setup Prompt" and paste it into the app. More in [the guide](https://plic.vpolabs.com/guides/connect-claude-to-email/).

## All the tools

| Tool | What it does |
|---|---|
| **Read and search** | |
| `plic_status` | Says whether Plic is open and what Claude may do |
| `list_accounts` | Lists the addresses Claude may use |
| `list_mailboxes` | Lists an address's folders and labels, with counts |
| `search_mail` | Searches the mail on this Mac |
| `search_server` | Searches older mail at your email provider |
| `list_messages` | Lists the inbox, unread, starred, snoozed, sent, drafts, or today's mail |
| `get_message` | Reads one message: its text, its links, and the names and sizes of attachments |
| `get_thread` | Reads a whole conversation |
| `open_in_plic` | Offers to show you a conversation in Plic |
| **Also write drafts** | |
| `create_draft` | Writes a new message, a reply or a forward in Drafts |
| `update_draft` | Changes a draft Claude wrote |
| `discard_draft` | Deletes a draft Claude wrote |
| `send_draft` | Shows you the draft in Plic, where you send it, schedule it or cancel |
| **Also organize** | |
| `archive` | Archives conversations |
| `mark_read` | Marks conversations read or unread |
| `star` | Stars messages, or takes stars off |
| `move` | Moves conversations to a folder or label of the same address |
| `snooze` | Snoozes conversations until a time you name |
| `set_label` | Puts a label on conversations, or takes it off |
| `follow_up` | Has Plic remind you if nobody answers your last message |
| `mute` | Mutes or unmutes conversations |
| `needs_reply` | Takes a conversation's questions out of Plic's Summary |

## License

The files in this repository are under the MIT license. Plic itself is a separate app with its own terms.
