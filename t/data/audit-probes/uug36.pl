my @r; push @r, 1 <=> 2, 2 <=> 1, 1 <=> 1, "a" cmp "b", "b" cmp "a", "a" cmp "a", 10 <=> 9, "10" cmp "9", "abc" cmp "ab", -1 <=> 1, 1.5 <=> 1.25, "1.0" <=> 1, "1.0" cmp "1"; print "@r\n";
