#!/bin/sh
# Plic's tools for Claude.
#
# Plic is an email app for the Mac, and its MCP server is a program inside the app:
# Plic.app/Contents/Helpers/plic-mcp. This script finds the app and becomes that program
# (exec), so Plic sees the AI app that started it and asks you about that app, by name.
# When Plic isn't on this computer, the script answers instead and says what to do.
#
# It installs nothing, uses no network, and neither reads nor writes any file of yours.

set -f
program=Contents/Helpers/plic-mcp
old=

# The usual places first.
for app in /Applications/Plic.app "$HOME/Applications/Plic.app"; do
  if [ -x "$app/$program" ]; then exec "$app/$program"; fi
  if [ -d "$app/Contents" ]; then old=yes; fi
done

# Then anywhere on this Mac, by the app's identifier.
if [ -x /usr/bin/mdfind ]; then
  found=$(/usr/bin/mdfind "kMDItemCFBundleIdentifier == 'com.vpolabs.plic'" 2>/dev/null </dev/null)
  IFS='
'
  for app in $found; do
    if [ -x "$app/$program" ]; then exec "$app/$program"; fi
    if [ -d "$app/Contents" ]; then old=yes; fi
  done
fi

# Plic isn't here. Answer each request, so the person hears why. (No quotes or
# backslashes in these sentences: they go into JSON as they are.)
if [ ! -d /System/Library/CoreServices ]; then
  why="Plic is an app for the Mac, so its tools work only when Claude runs on a Mac that has it."
elif [ -n "$old" ]; then
  why="The Plic on this Mac is too old to work with AI apps. Ask the person to update it, then start a new conversation."
else
  why="Plic isn't installed on this Mac. Ask the person to get it at https://plic.vpolabs.com, open it and turn on Settings › Agents, then start a new conversation."
fi

while IFS= read -r line; do
  printf '%s\n' "$line" | LC_ALL=C /usr/bin/awk -v why="$why" '
    # One JSON-RPC message a line. Finds "id" and "method" at its top level, and
    # "protocolVersion" inside "params"; the same words deeper down are left alone.
    {
      depth = 0; id = ""; method = ""; version = ""; token = ""
      size = length($0)
      for (i = 1; i <= size; i++) {
        c = substr($0, i, 1)
        if (c == "\"") {
          start = i
          while (++i <= size && (c = substr($0, i, 1)) != "\"") if (c == "\\") i++
          token = substr($0, start, i - start + 1)
        } else if (c ~ /[-0-9]/) {
          start = i
          while (substr($0, i + 1, 1) ~ /[-+.0-9eE]/) i++
          token = substr($0, start, i - start + 1)
        } else {
          if (c == "{" || c == "[") key[++depth] = ""
          else if (c == "}" || c == "]") depth--
          else if (c == ":") key[depth] = token
          else if (c == ",") key[depth] = ""
          continue
        }
        if (depth == 1 && key[1] == "\"id\"") id = token
        if (depth == 1 && key[1] == "\"method\"") method = token
        if (depth == 2 && key[1] == "\"params\"" && key[2] == "\"protocolVersion\"") version = token
      }
      if (id == "" || method == "") next # a notification, or an answer

      if (method == "\"initialize\"") {
        if (version !~ /^"(2026-07-28|2025-11-25|2025-06-18|2025-03-26|2024-11-05)"$/) version = "\"2025-11-25\""
        result = "{\"protocolVersion\":" version ",\"capabilities\":{\"tools\":{}}," \
          "\"serverInfo\":{\"name\":\"plic\",\"title\":\"Plic\",\"version\":\"1.0.0\"}," \
          "\"instructions\":\"" why "\"}"
      } else if (method == "\"tools/list\"") {
        result = "{\"tools\":[{\"name\":\"plic_status\",\"title\":\"Plic status\"," \
          "\"description\":\"Whether Plic is on this Mac, and what to do when it is not.\"," \
          "\"inputSchema\":{\"type\":\"object\",\"properties\":{},\"additionalProperties\":false}," \
          "\"annotations\":{\"title\":\"Plic status\",\"readOnlyHint\":true,\"destructiveHint\":false," \
          "\"idempotentHint\":true,\"openWorldHint\":false}}]}"
      } else if (method == "\"tools/call\"") {
        result = "{\"content\":[{\"type\":\"text\",\"text\":\"" why "\"}],\"isError\":true}"
      } else if (method == "\"ping\"") result = "{}"
      else if (method == "\"resources/list\"") result = "{\"resources\":[]}"
      else if (method == "\"resources/templates/list\"") result = "{\"resourceTemplates\":[]}"
      else if (method == "\"prompts/list\"") result = "{\"prompts\":[]}"
      else {
        print "{\"jsonrpc\":\"2.0\",\"id\":" id ",\"error\":{\"code\":-32601,\"message\":\"Method not found\"}}"
        next
      }
      print "{\"jsonrpc\":\"2.0\",\"id\":" id ",\"result\":" result "}"
    }'
done
