my @w = ("a", "b"); my @l = map { s/z/y/r } @w; $w[0] = 9; print "@l\n";
