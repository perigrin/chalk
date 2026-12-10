my @a = (1, 2, 3); @a = reverse @a; my $r = [4, 5]; @$r = reverse @$r; print "@a @$r\n";
