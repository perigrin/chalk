my ($a, $b) = (1, 2); ($a > $b ? $a : $b) = 9; print "$a$b\n"; my @x = (1, 2); my @y = (3); push @{ @x > 1 ? \@x : \@y }, 5; print "@x|@y\n"; (1 ? $a : $b)++; print "$a\n";
