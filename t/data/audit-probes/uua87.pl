my @a = (3,1,2); my $r = \@a; @a = sort { $a <=> $b } @a; print "@$r\n";
