my $x = 1; my $y = 2; sub sw { @_[0, 1] = @_[1, 0] } sw($x, $y); print "$x$y\n";
