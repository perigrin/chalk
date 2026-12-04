my @a = sort { $a <=> $b } (3, 1, 2); my $n = "nan" + 0; my @c = map { defined($_ <=> $n) ? "d" : "u" } 1, 2; print "@a@c\n";
