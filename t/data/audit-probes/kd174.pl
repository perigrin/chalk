our @a = (1, 2); sub g { local $a[0] = 'L'; $a[0] .= 'z'; push @a, 3; print "@a " } g(); print "@a\n";
