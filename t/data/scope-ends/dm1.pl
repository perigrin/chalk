use v5.42; no warnings;
our %h = (d => 1); local $h{d} = 2; print "a\n"; END { print "E$h{d}\n" }
