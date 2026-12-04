my $n = "nan" + 0; my $r = 1 <=> $n; my $q = $n <=> $n; print defined $r ? "d" : "u", defined $q ? "d" : "u", "\n";
