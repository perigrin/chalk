use v5.38; my $n = 0; my @s = sort { $n++; $a <=> $b } 3, 1, 2; say "@s", $n > 0 ? "c" : "z";
