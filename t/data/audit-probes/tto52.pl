sub c1 { for my $i (@_) { return $i if $i > 2 } e0() } sub e0 { () } my @a = (c1(1), c1(3), c1()); print scalar(@a), "\n";
