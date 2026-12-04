sub c1 { my $x = shift; unless ($x) { return "t" } () } my @a = c1(1); print scalar(@a), "\n";
