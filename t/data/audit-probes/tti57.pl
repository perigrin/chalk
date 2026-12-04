my $x = 1; my $f = sub { my $x = $x + 1; $x }; my $g = sub { $x++ }; print $f->(), $g->(), $f->(), $x, "\n";
