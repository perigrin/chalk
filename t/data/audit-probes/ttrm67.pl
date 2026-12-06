sub cmpf { my ($x, $y) = @_; $x <=> $y } my @s = sort { cmpf($a, $b) } 3, 1, 2; print "@s\n";
