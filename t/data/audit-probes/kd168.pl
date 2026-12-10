our @a = (1, 2, 3); sub g { local @a[0, 1] = ('x', 'y'); print "@a " } g(); print "@a\n";
