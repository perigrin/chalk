use v5.42; no warnings;
our %h = (d => 1); delete local $h{d}; print "a\n"; END { print "E", scalar(keys %h), "\n" }
