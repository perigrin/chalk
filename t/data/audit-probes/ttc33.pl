sub c1 { my $x = shift; die "d\n" if $x; () } my @a = (c1(0), eval { c1(1) }); print scalar(@a), "\n";
