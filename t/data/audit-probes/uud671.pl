$, = ""; sub g { $0 = "z"; join ",", map { $_ // "u" } @_ } print g($0 ne ""), "\n";
