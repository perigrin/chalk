sub c1 { my $x = shift; $x and return "t"; my @e; (@e, 1, @e) } my @a = c1(0); print scalar(@a), "\n";
