my @nested = sort { $a <=> $b } map { (sort { $b <=> $a } @$_)[0] } [1, 5], [3, 2], [4, 0]; print "@nested\n";
