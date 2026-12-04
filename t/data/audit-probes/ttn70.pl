my $x = 1; my $y = 5; my $f = sub { $_[1] = "w"; join(",", @_) }; print $f->($x, (($x, $y) = ($y, $x))), "$x$y\n";
