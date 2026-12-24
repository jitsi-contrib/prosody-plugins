# Kick Duplicate User

This plugin keeps only the latest connection of a user in a room. When a user
joins with the same `context.user.id` in the token as an occupant who is already
there, the earlier occupant is kicked.

This is useful when a browser crashes or the network drops and the user joins
again right away. Without the plugin, the old connection stays in the meeting as
a frozen second participant until the server notices that it is gone.

It also means that a user can't be in the same room from two devices or two tabs
at the same time. The one that joined last stays.

> **Warning**: `context.user.id` must be unique for each user. If different
> users have the same `id` in their tokens, they kick each other.

Occupants without a `context.user.id`, such as guests, `jicofo` and `jibri`, are
ignored.

## Installation

- Copy this script to the Prosody plugins folder. It's the following folder on
  Debian

  ```bash
  cd /usr/share/jitsi-meet/prosody-plugins/
  wget -O mod_kick_duplicate_user.lua https://raw.githubusercontent.com/jitsi-contrib/prosody-plugins/main/kick_duplicate_user/mod_kick_duplicate_user.lua
  ```

- Enable module in your prosody config.

  _/etc/prosody/conf.d/meet.mydomain.com.cfg.lua_

  ```lua
  Component "conference.meet.mydomain.com" "muc"
    modules_enabled = {
      ...
      ...
      "kick_duplicate_user";
    }
  ```

- Restart the services

  ```bash
  systemctl restart prosody.service
  ```

## Token example

```json
{
  "context": {
    "user": {
      "id": "7f6c1b1e",
      "name": "myname"
    }
  }
}
```
