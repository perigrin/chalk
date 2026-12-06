sub l { (3, 1, 2) } print join(",", sort { $a <=> $b } l()), "\n";
