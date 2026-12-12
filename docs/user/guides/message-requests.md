---
title: Message someone who doesn't have your key
---

# Message someone who doesn't have your key

A MeshCore direct message is encrypted between two radios, and that only works
once each radio holds the other's public key. If the person you are writing to
has never heard your advert, their radio cannot read your message and drops it.
You see a message that failed for no visible reason.

A **message request** is the way round that. Your radio introduces you first.
The receiving radio checks the introduction, **holds your message**, and offers
you as a contact. Your message is delivered once a person there accepts you.

Message requests need Offband firmware with message-request support **on both
radios**. With stock firmware, another fork, or an older Offband build on either
end, direct messages behave exactly as they always have: a message to someone
who does not hold your key fails. Nothing in the app changes and nothing extra
is sent.

## Send one

Nothing to turn on, and nothing different to do. Write to the contact as usual.
If their radio does not hold your key and it supports message requests, your
radio sends the message as a request instead of a plain direct message.

The message then sits in the chat marked **Waiting for them to accept your
message request**, with its own icon rather than the sent or failed one. It is
not being retried while it waits, because it is waiting on a person rather than
on the mesh.

## What you see next

| In the chat | What happened |
|---|---|
| The check mark and a round-trip time | They accepted. The message was delivered normally. |
| **They declined your message request** | Someone at the other end turned it down. |
| **The request expired before anyone answered** | Their radio gave up waiting. |
| **Their radio could not take the request right now** | Their radio had no room for it. Worth trying again later. |
| **You are blocked on their radio** | They have blocked you. Another request will not get through. |
| **They do not accept message requests** | Their radio has message requests turned off. |
| **Not accepted. They may not have seen the request.** | A day passed with no answer either way. |

The last row is the app's own limit rather than anything their radio said. The
app waits a day, and then stops claiming to be waiting, because a request
nobody ever answers should not look like one that is still in progress.

## When someone sends you one

A request waiting on you appears at the top of the **DMs** tab, above your
conversations. The tab shows a dot while anything is waiting, and you get a
notification saying the sender wants to message you, once per sender rather
than every time your radio reconnects.

If the app is open on another screen when the request arrives, a banner slides
down from the top saying who it is, with **View** to go straight to DMs. If
several arrived at once it says how many. One that arrived while the app was
closed or in the background shows its banner the next time you open the app,
since that is the moment you are most likely to have missed the notification.

Each waiting request shows:

- the name the sender chose,
- the start of their public key,
- how many messages their radio is holding for you,
- **Accept** and **Decline**.

**The name is not proof of who they are.** It is signed by their key, so
nobody else can send a request under that key, but the sender picked the name
itself and anyone can pick any name. The key is shown next to it for that
reason. If the name is someone you know, it is worth confirming the key with
them another way before accepting.

**Accept** adds the sender to your contacts, and that is what releases the
messages their radio is holding: they arrive as an ordinary conversation, and
the sender sees their message delivered. **Decline** tells their radio you
turned it down, and they see that in their chat.

A request can also disappear on its own, without you doing anything. Their
radio stops holding a message after a while, and a request nobody answered
goes with it.

If your radio's contact list is full, accepting needs room first. The app asks
which contact to remove.

## Try again

A request that was not accepted can be sent again: write a new message to the
same contact. Whether that helps depends on the reason. A radio that had no room
may have room later; a radio that has requests turned off, or that has blocked
you, will answer the same way every time.

If you need to reach someone whose radio will not take a request, send them your
contact QR code or your contact link instead, from the menu on the
[Contacts](contacts-and-messages.md#add-a-contact) tab. Those work even if the
person has never heard your advert, and once they add you, ordinary direct
messages work in both directions.

## Troubleshooting

### My message failed instead of waiting

Their radio does not support message requests, or yours does not. Both ends need
Offband firmware with support for it. Check your radio's firmware version under
**Settings**, and ask the other person to check theirs.

### It says waiting and nothing has changed for hours

That is the normal state while nobody has answered. Accepting is a person
tapping something on their phone, so it takes as long as it takes. After a day
the app stops waiting and says the request was not accepted.

### It said waiting, then said not accepted, and later the message arrived

The app gives up after a day. If the person accepts later than that, their radio
may still deliver the message even though the app had already stopped waiting.
The message was genuinely sent; only the app's label was out of date.

### They say they accepted but I still see waiting

The confirmation has to travel back over the mesh, so it can lag behind their
tap, or be lost if the route broke. Send a fresh message. If that one is
delivered normally, you are in each other's contacts and the introduction
worked.
