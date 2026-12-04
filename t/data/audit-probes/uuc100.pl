sub f { wantarray ? "l" : "s" } my ($a, $b) = (f(), f()); my $c = (f(), f()); my @d = sort(f()); print "$a$b$c@d\n";
