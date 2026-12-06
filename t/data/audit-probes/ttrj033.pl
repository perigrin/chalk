my @x = (1, 2); sub o :lvalue { $x[$_[0]] } o(1) = 9; o(0)++; print "@x\n";
