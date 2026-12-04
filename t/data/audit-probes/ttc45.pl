sub c1 { my $x = shift; do { return "t" } if $x; () } my @a = (c1(0), c1(1)); print scalar(@a), "\n";
