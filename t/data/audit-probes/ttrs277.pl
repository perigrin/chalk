my $f = sub { (3, 1, 2) }; my @s = sort { $a <=> $b } $f->(); print "@s\n";
