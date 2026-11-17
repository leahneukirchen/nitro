require './t/case'

with_fixture "sv_a/setup!" => <<EOF_SETUP do |svdir|
#!/bin/sh
sleep 1
EOF_SETUP
  testcase(svdir) { |events|
    events.poll_for(["ONESHOT", "sv_a"])
    match_seq?(events, [["SETUP", "sv_a"], ["ONESHOT", "sv_a"]])

    events.clear
    `nitroctl restart sv_a`

    events.poll_for(["ONESHOT", "sv_a"])
    match_seq?(events, [["DOWN", "sv_a"], ["SETUP", "sv_a"], ["ONESHOT", "sv_a"]])
  }
end
