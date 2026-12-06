my @a = (1, 2, 3); sub el :lvalue { $a[$_[0]] } el(1) = 9; el(0)++; el(2) .= "!"; print "@a\n";
