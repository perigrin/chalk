use v5.42; no warnings;
my @k = (3); sub f { print "f@k\n" } undef @k; f(); push @k, 4; f();
