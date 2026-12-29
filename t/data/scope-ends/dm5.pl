use v5.42; no warnings;
our @k; sub f { push @k, 7 } f(); undef @k; print "k@k\n";
