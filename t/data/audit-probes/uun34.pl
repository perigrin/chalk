sub c1 { my $x = shift; $x and print ""; () } my @a = c1(0); print scalar(@a), "\n";
