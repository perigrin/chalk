sub c1 { eval { 5 } } my @a = c1(); print scalar(@a), "@a\n";
