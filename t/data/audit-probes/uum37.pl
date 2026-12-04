my %h; sub f { defined $_[0] ? 1 : 0 } my $r = f($h{a}{b}); print exists $h{a} ? "viv" : "no", "\n"; my @a; my $s = f($a[1][2]); print scalar(@a), "\n";
