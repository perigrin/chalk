sub c1 { eval { return (5, 6) } } my @a = c1(); print scalar(@a), "@a\n";
