my @a = (1); sub g { local $a[3] = 'x'; print scalar(@a) } g(); print scalar(@a), "\n";
