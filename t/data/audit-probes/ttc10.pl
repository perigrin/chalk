sub c1 { my $x = shift; return "t" if $x; my @e = (); return @e } my @a = (c1(0), c1(1)); print scalar(@a), "\n";
