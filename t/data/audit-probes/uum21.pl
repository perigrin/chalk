my $x = 1; sub f { my $r = \$_[0]; $x = 5; $$r } print f($x), "\n";
