require './t/case'

with_fixture "sv_a/run" => <<EOF_A, "sv_a/finish!" => <<EOF_B do |svdir|
not executable
EOF_A
#!/bin/sh
nitroctl down .
EOF_B
  testcase(svdir) { |events|
    # service is FATAL, but finish script marks it as DOWN
    events.poll_for(["DOWN", "sv_a"])
    match_seq?(events, [["FATAL", "sv_a"], ["DOWN", "sv_a"]])

    `nitroctl` =~ /DOWN sv_a/  or raise "did not stay down"
  }
end
