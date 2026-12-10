our @a = (1, 2, 3); sub g { local $a[1] = 'x'; print "@a " } g(); print "@a\n";
