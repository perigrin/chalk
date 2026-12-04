my $n = "nan" + 0; my @s = sort { ($a <=> $b) // 0 } 2, 1; print "@s\n";
