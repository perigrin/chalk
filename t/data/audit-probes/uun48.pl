sub c1 { my $x = shift; $x and return "t"; "end" } sub c2 { my $x = shift; $x and return "t"; (1, 2) } my @a = (c1(0), c2(0)); print "@a\n";
