sub w { my $fh = shift; print $fh @_ } w(\*STDOUT, "a", "b", "\n"); w(*STDOUT, "c\n");
