sub f { return (1, 2, 3)[1] } sub g { return (4, 5, 6) } my ($a) = g(); my $b = g(); my $c = (g())[0]; print f(), $a, $b, $c, "\n";
