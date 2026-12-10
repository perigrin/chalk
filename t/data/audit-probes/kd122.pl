sub g { my $w = wantarray; return $w ? 'L' : 'S' } my @x = map { g() } 1 .. 2; my $y = join ',', g(), scalar(g()); print "@x $y\n";
