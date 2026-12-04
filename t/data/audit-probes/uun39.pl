sub c1 { my $x = shift; $x and return ("t", "u"); () } my @a = (c1(0), c1(1)); print scalar(@a), "\n";
