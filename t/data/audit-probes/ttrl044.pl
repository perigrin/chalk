eval { my @a = (1); my $x = $a[0]->[0] }; print $@ ? "died\n" : "ok\n";
