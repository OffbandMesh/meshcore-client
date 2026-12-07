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
