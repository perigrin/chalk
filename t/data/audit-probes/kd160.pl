my @a = (1, 2); my $r = \$a[0]; @a = sort { $b <=> $a } @a; $$r = 'z'; print "@a\n";
