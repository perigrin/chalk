sub by2($$) { my ($x, $y) = @_; $x <=> $y } my @a = sort by2 3, 1, 2; print "@a\n";
