my @a = (0) x 3; sub ch { $a[1] = 4 } ch(); print "@a\n"; my @b = (0) x 3; my $c = sub { $b[2] = 6 }; $c->(); print "@b\n"; our @g = (0) x 2; sub cg { $g[0] = 1 } cg(); print "@g\n";
