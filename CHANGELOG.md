# Changelog

## 0.2.0

- `c:MemBot.handle_request/2` gets the whole request as a `MemBot.Request`: its id, action
  and data, and when it was sent (`sent_at`, the phone's clock), how long it travelled
  (`age_ms`) and when the node received it (`received_at`), from a `mem-botd` that sends
  them. `MemBot.Request.expected_sent_at/1` gives the time the node's clock and the travel
  time point to, to check the phone's against. `handle_request/3` and `/4` work as before.

## 0.1.0

- Client for the local link of `mem-botd`: `hello` (the service's card), requests to a
  `MemBot` handler, answers (`state` and `data`), pushes with the node's `ok` / `error`,
  reconnection with backoff.
- `MemBot.Value.check/1`: no floats, at most eight levels, at most 1024 items.
- `c:MemBot.handle_request/4`: the handler may take the request's id (to recognise a request
  sent again, or to answer later); `MemBot.answer/5` answers a request after `:noreply`.
- A `hello` that arrives in the same packet as the upgrade's answer is kept (it was dropped:
  no card until the next reconnect).
