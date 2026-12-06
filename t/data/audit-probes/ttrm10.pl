my @a = sort { $a cmp $b } ("a b", "a", "ab", "", " a"); print join("|", @a), "\n";
