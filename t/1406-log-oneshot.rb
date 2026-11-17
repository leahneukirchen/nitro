require './t/case'

with_fixture "sv_a/setup!" => <<EOF_A, "sv_a/finish!" => <<EOF_B, "sv_a/log=" => "../mylog", "mylog/run!" => <<EOF_C do |svdir|
#!/bin/sh
ruby -e 'exit STDOUT.stat.pipe?'
echo $? >checkstdout
echo 1
echo 2
EOF_A
#!/bin/sh
echo 3
EOF_B
#!/bin/sh
ruby -e 'exit STDIN.stat.pipe?'
echo $? >checkstdin
exec cat >mylog.txt
EOF_C
  testcase(svdir) { |events|
    events.poll_for(["ONESHOT", "sv_a"])
    events.poll_for(["UP", "mylog"])
    sleep 0.5

    File.read(File.join(svdir, "sv_a/checkstdout")) == "0\n"  or raise "no output pipe created"
    File.read(File.join(svdir, "mylog/checkstdin")) == "0\n"  or raise "no input pipe created"

    File.read(File.join(svdir, "mylog/mylog.txt")) == "1\n2\n"  or raise "wrong log 1"

    `nitroctl restart sv_a`
    sleep 0.5

    File.read(File.join(svdir, "mylog/mylog.txt")) == "1\n2\n3\n1\n2\n"  or raise "wrong log 2"

    `nitroctl fast-restart mylog`
    `nitroctl restart sv_a`
    sleep 0.5

    File.read(File.join(svdir, "mylog/mylog.txt")) == "3\n1\n2\n"  or raise "wrong log 3"
  }
end
