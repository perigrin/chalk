use v5.42; no warnings;
our @k = (3); for (1,2) { undef @k; push @k, $_ } print "c@k\n";
