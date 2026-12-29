use v5.42; no warnings;
our @k = (3); undef @k; for my $x (@k) { print "x$x\n" } my @c = @k; print "c@c\n";
