sub c1 { my $x = shift; if ($x) { "t" } else { () } } my @a = (c1(0), c1(1)); print scalar(@a), "\n";
