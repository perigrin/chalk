sub c1 { scalar(e2()) } sub e2 { (4, 5) } my @a = c1(); print scalar(@a), "@a\n";
