sub c1 { my $x = shift; return "t" if $x; () } sub c2 { return c1(@_) } my @a = (c2(0), c2(1)); print scalar(@a), "\n";
