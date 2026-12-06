my $x = 5; sub o :lvalue { $x } local $_ = 1; (o(), my $z) = (8, 9); print "$x $z\n";
