my @a = (1); $a[$#a + 1] = 'n'; $a[-1] .= 'z'; print "@a ", scalar(@a), "\n";
