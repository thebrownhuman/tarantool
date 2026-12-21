local t = require('luatest')
local server = require('luatest.server')

local g = t.group()

g.before_all(function(cg)
    cg.server = server:new()
    cg.server:start()
end)

g.after_all(function(cg)
    cg.server:drop()
end)

-- Applications must not be able to override the built-in events from the
-- 'internal.' namespace, e.g. the ballot used by appliers.
g.test_broadcast_internal_event = function(cg)
    cg.server:exec(function()
        local ballot = box.watch_once('internal.ballot')
        t.assert_equals(type(ballot), 'table')
        t.assert_error_msg_content_equals(
            "System event can't be override",
            box.broadcast, 'internal.ballot', 'not a ballot')
        t.assert_error_msg_content_equals(
            "System event can't be override",
            box.broadcast, 'internal.ballot')
        t.assert_error_msg_content_equals(
            "System event can't be override",
            box.broadcast, 'internal.foo', 'bar')
        t.assert_equals(box.watch_once('internal.ballot'), ballot)
        -- Keys which only look similar are still allowed.
        box.broadcast('internal', 'foo')
        t.assert_equals(box.watch_once('internal'), 'foo')
        box.broadcast('internalfoo', 'bar')
        t.assert_equals(box.watch_once('internalfoo'), 'bar')
    end)
end
