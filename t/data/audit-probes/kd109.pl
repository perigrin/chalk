sub f { wantarray ? 'L' : 'S' } my $x = f() || 'z'; my @y = (f() ? f() : 0); print "$x @y ${\ f()} @{[f()]}\n";
