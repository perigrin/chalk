my $x = 1; my $y = 5; my $f = sub { scalar @_ }; print $f->($x, (($x, $y) = ($y, $x, 3))), "\n";
