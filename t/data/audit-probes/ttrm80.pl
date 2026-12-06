my @words = split " ", "the quick brown fox"; print join(" ", sort { length $b <=> length $a or $a cmp $b } @words), "\n";
