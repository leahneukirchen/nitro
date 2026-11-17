require './t/case'

with_fixture "sv_a/setup!" => <<EOF_SETUP, "sv_a/finish!" => <<EOF_FINISH do |svdir|
#!/bin/sh
sleep 1
EOF_SETUP
#!/bin/sh
echo "$@" >args
exit 1
EOF_FINISH
  testcase(svdir) { |events|
    events.poll_for(["ONESHOT", "sv_a"])
    match_seq?(events, [["SETUP", "sv_a"], ["ONESHOT", "sv_a"]])

    events.clear
    `nitroctl down sv_a`
    File.read(File.join(svdir, "sv_a", "args")) == "0 0\n"  or raise "args wrong"

    `nitroctl restart sv_a`
    events.poll_for(["ONESHOT", "sv_a"])
    match_seq?(events, [["DOWN", "sv_a"], ["SETUP", "sv_a"], ["ONESHOT", "sv_a"]])
  }
end
