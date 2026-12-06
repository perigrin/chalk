sub t { my $x = shift; $x == 1 ? e0() : $x == 2 ? "two" : (3, 3) } sub e0 { () } print scalar(my @a = t(1)), scalar(my @b = t(2)), scalar(my @c = t(3)), "\n";
