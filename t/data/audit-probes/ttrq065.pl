my ($p, $q) = (1, 2); sub pick :lvalue { $_[0] ? $p : $q } pick(1) = 10; pick(0) = 20; print "$p $q\n";
