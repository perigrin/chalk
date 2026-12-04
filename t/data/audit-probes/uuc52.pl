our $i = "g"; sub pr { $i } my @r; for $i (1..2) { push @r, pr() } print "@r $i\n";
