my @a = ("b\n", "a\n"); my @s = sort { chomp $a; $a cmp $b } @a; print length("@a"), "[@s]" =~ tr/\n//dr, "\n";
