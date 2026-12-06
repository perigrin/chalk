my @s = reverse(sort { $a <=> $b } 3, 1, 2); my $str = join "", reverse sort qw(b a c); print "@s $str\n";
