sub g { my @a = (1, 2, 3); grep { $_ > 1 } @a } sub m2 { map { $_ * 2 } 1 .. 3 } my $x = g(); my $y = m2(); print "$x $y\n";
