sub c1 { my $x = shift; unless ($x) { () } else { "t" } } my @a = (c1(0), c1(1)); print scalar(@a), "\n";
