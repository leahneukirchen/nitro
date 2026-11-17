require './t/case'

with_fixture "sv_a/setup!" => <<EOF_SETUP, "sv_a/finish!" => <<EOF_FINISH do |svdir|
#!/bin/sh
exit 111
EOF_SETUP
#!/bin/sh
echo "$@" >args
exit 1
EOF_FINISH
  testcase(svdir) { |events|
    events.poll_for(["FATAL", "sv_a"])
    match_seq?(events, [["SETUP", "sv_a"], ["FATAL", "sv_a"]])

    File.read(File.join(svdir, "sv_a", "args")) == "111 0\n"  or raise "args wrong"
  }
end
