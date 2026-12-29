use v5.42; no warnings;
our @k = (3); sub f { undef @k } f(); print "f@k\n";
