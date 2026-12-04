my @a = (1, 2, 3); my @b = @a; my $r = \@a; my @c = @$r; my $s = [@a]; push @b, 4; push @$r, 5; push @c, 6; push @$s, 7; print "@a|@b|@c|@$s\n";
