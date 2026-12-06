my @a = (3, 1, 2); my $s = join ",", sort { $a <=> $b } @a; my $c = scalar(my @t = sort @a); print "$s $c\n";
