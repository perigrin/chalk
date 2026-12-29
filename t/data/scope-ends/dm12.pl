use v5.42; no warnings;
our @k = (3); sub f { print "f@k\n" } undef @k; f();
