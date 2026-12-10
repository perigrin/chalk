my @a = (1, 2); my $r = \@a; my $e = \$r->[1]; push @$r, 3; $$e = 'b'; print "@a\n";
