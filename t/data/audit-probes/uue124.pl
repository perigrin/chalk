$_ = "t"; for (1..2) { print } print; print "\n"; for my $x (1..2) { print $_ } print "\n"; my @a = map { $_ . $_ } qw(a b); print "@a$_\n"; { local $_ = "in"; s/i/o/; print } print "$_\n";
