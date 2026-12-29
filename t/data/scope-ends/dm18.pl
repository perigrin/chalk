use v5.42; no warnings;
our @k = (3); undef @k if @ARGV == 0; print "c@k\n";
