my $x = 5; sub o :lvalue { $x } sub set { $_[0] = 3 } set(o()); print "$x\n";
