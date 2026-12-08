my @a = (1, 2); my $r = \@a; my @c = @a; $c[0] = 'x'; print "@a|@c\n";
