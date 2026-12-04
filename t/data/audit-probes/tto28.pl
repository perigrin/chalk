my $x = 1; my $y = 5; my $f = sub { join(",", @_) }; my @r = ($f->($y, (($x, $y) = ($y, $x))), $f->($x, $y)); print "@r\n";
