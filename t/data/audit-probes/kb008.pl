our $acc = 'x'; { local $acc = 'y'; for (1 .. 2) { $acc .= $_ } print "$acc\n" } print "$acc\n";
