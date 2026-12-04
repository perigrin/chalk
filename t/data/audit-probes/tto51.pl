sub c1 { my $x = shift; $x and return ("a", "b"); ((), ()) } my @a = (c1(1), c1(0)); print scalar(@a), "\n";
