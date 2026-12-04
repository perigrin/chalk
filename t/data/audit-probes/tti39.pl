my @f = (0, 1); push @f, $f[-1] + $f[-2] while @f < 15; print "@f\n";
