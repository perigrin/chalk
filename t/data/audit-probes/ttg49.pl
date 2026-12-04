my @n = ("b", "A", "c", "B", "a"); print join(",", sort @n), " ", join(",", sort { lc $a cmp lc $b or $a cmp $b } @n), " ", join(",", sort { $b cmp $a } @n), "\n";
