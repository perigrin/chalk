sub c1 { my $x = shift; if ($x) { return "t" } else { return () } } my @a = (c1(0), c1(1)); print scalar(@a), "\n";
