## bugfix/box

* Fixed `box.broadcast()` allowing applications to override built-in events
  from the `internal.` namespace, such as `internal.ballot`. A forged ballot
  could break applier connections (gh-13997).
